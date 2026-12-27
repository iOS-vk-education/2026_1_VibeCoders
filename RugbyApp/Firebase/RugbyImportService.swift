
import Foundation

final class RugbyImportService {

    static let shared = RugbyImportService()

    private init() {}

    func processAndSave(
        _ rugbyMatches: [RugbyMatch]
    ) async throws -> (loaded: Int, saved: Int, skipped: Int) {

        var matchesToSave: [Match] = []
        var skipped = 0

        print("========== НАЧАЛО ИМПОРТА ==========")
        print("Получено матчей: \(rugbyMatches.count)")

        for rugbyMatch in rugbyMatches {

            do {
                let match = try MatchMapper.map(rugbyMatch)
                matchesToSave.append(match)

            } catch {
                skipped += 1

                print("""
                ОШИБКА ПРЕОБРАЗОВАНИЯ:
                \(rugbyMatch.firstTeam) — \(rugbyMatch.secondTeam)
                Причина: \(error.localizedDescription)
                """)
            }
        }

        // Сохраняем все преобразованные матчи
        try await FirebaseService.shared.saveMatches(
            matches: matchesToSave
        )

        print("""
        ========== ИТОГ ИМПОРТА ==========
        Найдено: \(rugbyMatches.count)
        Сохранено: \(matchesToSave.count)
        Пропущено: \(skipped)
        =================================
        """)

        return (
            rugbyMatches.count,
            matchesToSave.count,
            skipped
        )
    }
}
