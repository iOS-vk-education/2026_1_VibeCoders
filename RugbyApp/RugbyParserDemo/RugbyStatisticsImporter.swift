import Foundation

final class RugbyStatisticsImporter {

    static let shared = RugbyStatisticsImporter()

    private let parser = MatchStatisticsParser()

    private init() {}

    func import2026Statistics() async throws {

        print("Начинаем загрузку списка матчей за 2026 год")

        let matches = try await RugbyMatches.loadLast(days: 7)

        print("Всего найдено матчей на странице: \(matches.count)")

        let championshipMatches = matches.filter {
            $0.tournament.localizedCaseInsensitiveContains(
                "Чемпионат России 2026"
            )
        }

        print("Матчей чемпионата для импорта: \(championshipMatches.count)")
        
        

        guard !championshipMatches.isEmpty else {
            print("Матчи нужного турнира не найдены")
            return
        }

        var savedCount = 0
        var failedCount = 0

        for match in championshipMatches {

            try Task.checkCancellation()

            guard let url = URL(string: match.id),
                  !url.lastPathComponent.isEmpty else {

                print("Некорректная ссылка: \(match.id)")
                failedCount += 1
                continue
            }

            let documentID = url.lastPathComponent

            do {
                print("""
                Загружаем статистику:
                \(match.firstTeam) — \(match.secondTeam)
                \(match.id)
                """)

                let statistics = try await parser.fetchStatistics(
                    from: url,
                    homeTeamName: match.firstTeam,
                    awayTeamName: match.secondTeam
                )

                guard statistics.hasRealData else {
                    print("""
                    ℹ️ У матча нет статистики.
                    Это не считается ошибкой загрузки.
                    Матч: \(match.firstTeam) — \(match.secondTeam)
                    """)

                    continue
                }

                try await FirebaseService.shared.saveMatchStatistics(
                    statistics: statistics,
                    matchId: documentID
                )

                savedCount += 1

                print("Статистика сохранена: \(documentID)")

            } catch {

                failedCount += 1

                print("""
                Ошибка загрузки статистики:
                Матч: \(match.firstTeam) — \(match.secondTeam)
                Ошибка: \(error.localizedDescription)
                """)
            }

            try await Task.sleep(nanoseconds: 300_000_000)
        }

        print("""
        ========= ИТОГ ИМПОРТА =========
        Найдено матчей: \(championshipMatches.count)
        Успешно сохранено: \(savedCount)
        Ошибок: \(failedCount)
        ===============================
        """)
        if failedCount == championshipMatches.count {
            throw StatisticsImportError.incompleteImport(
                saved: savedCount,
                failed: failedCount
            )
        }
    }
}
