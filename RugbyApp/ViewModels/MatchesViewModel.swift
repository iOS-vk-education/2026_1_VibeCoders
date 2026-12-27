
import Foundation
import Combine

private enum MatchImportError: LocalizedError {
    case mappingFailed

    var errorDescription: String? {
        switch self {
        case .mappingFailed:
            return "Не все матчи удалось преобразовать в модель приложения."
        }
    }
}

@MainActor
final class MatchesViewModel: ObservableObject {

    @Published var matches: [Match] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let refreshInterval: TimeInterval = 6 * 60 * 60
    private let lastRefreshKey = "lastSuccessfulRugbyRefresh"

    private var refreshTask: Task<Void, Never>?

    func loadScreenData() async {

        loadFromCache()

        await loadFromFirebase()

        startBackgroundRefreshIfNeeded()
    }


    private func loadFromCache() {

        do {
            let cachedMatches = try LocalMatchesCache.shared.load()

            if !cachedMatches.isEmpty {
                matches = cachedMatches.filter {
                    RugbyTournamentFilter.contains($0.tournament)
                }
            }

        } catch {
            print("Ошибка чтения локального кэша: \(error)")
        }
    }

    func loadFromFirebase() async {

        do {
            let firebaseMatches =
                try await FirebaseService.shared.fetchMatches()

            let filteredMatches = firebaseMatches.filter {
                RugbyTournamentFilter.contains($0.tournament)
            }

            matches = filteredMatches

            try LocalMatchesCache.shared.save(matches)

            errorMessage = nil

            print("Загружено из Firebase: \(matches.count) матчей")

        } catch {

            print("Ошибка загрузки Firebase: \(error)")

            if matches.isEmpty {
                errorMessage = error.localizedDescription
            }

        }
    }


    func startBackgroundRefreshIfNeeded() {

        guard refreshTask == nil else {
            print("Обновление уже идет")
            return
        }

        let lastRefresh = UserDefaults.standard.object(
            forKey: lastRefreshKey
        ) as? Date

        let shouldRefresh: Bool

        if let lastRefresh {
            let elapsedTime = Date().timeIntervalSince(lastRefresh)
            shouldRefresh = elapsedTime >= refreshInterval
        } else {
            shouldRefresh = true
        }

        guard shouldRefresh else {
            print("Ещё не прошло 6 часов")
            return
        }

        print("Запускаем фоновое обновление...")

        refreshTask = Task(priority: .background) { [weak self] in

            guard let self else { return }

            await self.updateFirebaseFromParser()

            self.refreshTask = nil
        }
    }


    func updateFirebaseFromParser() async {
        guard !isLoading else { return }

        isLoading = true

        defer {
            isLoading = false
        }

        do {
            // 1. Запускаем настоящий парсер rugby.ru
            print("========== ОБНОВЛЕНИЕ МАТЧЕЙ ==========")
            print("Начинаем парсинг за последние 7 дней")

            let rugbyMatches = try await RugbyMatches.loadLast(days: 7)

            print("Получено матчей с rugby.ru: \(rugbyMatches.count)")

            // 2. Преобразуем RugbyMatch в Match
            var convertedMatches: [Match] = []
            var mappingErrors = 0

            for rugbyMatch in rugbyMatches {
                do {
                    let match = try MatchMapper.map(rugbyMatch)
                    convertedMatches.append(match)
                } catch {
                    mappingErrors += 1
                    print("""
                    Ошибка преобразования матча:
                    \(rugbyMatch.firstTeam) — \(rugbyMatch.secondTeam)
                    Причина: \(error.localizedDescription)
                    """)
                }
            }

            print("Успешно преобразовано: \(convertedMatches.count)")
            print("Ошибок преобразования: \(mappingErrors)")

            guard mappingErrors == 0 else {
                throw MatchImportError.mappingFailed
            }

            try await FirebaseService.shared.saveMatches(
                matches: convertedMatches
            )

            print("Матчи успешно сохранены в Firebase")

            let firebaseMatches = try await FirebaseService.shared.fetchMatches()

            matches = firebaseMatches.filter {
                RugbyTournamentFilter.contains($0.tournament)
            }

            try LocalMatchesCache.shared.save(matches)

            UserDefaults.standard.set(
                Date(),
                forKey: lastRefreshKey
            )

            errorMessage = nil

            print("Обновление завершено")
            print("Всего матчей в Firebase: \(matches.count)")
            print("Дата последнего обновления сохранена")
            print("========== КОНЕЦ ОБНОВЛЕНИЯ ==========")

        } catch {
            print("Ошибка обновления матчей: \(error.localizedDescription)")

            if matches.isEmpty {
                errorMessage = error.localizedDescription
            }
        }
    }
}
