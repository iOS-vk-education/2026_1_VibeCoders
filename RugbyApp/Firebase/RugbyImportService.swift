import Foundation

final class RugbyImportService {
    
    static let shared = RugbyImportService()
    
    private init() {}
    
    // Запуск импорта за весь год
    func importYear(
        _ year: Int
    ) async throws -> (loaded: Int, saved: Int, skipped: Int) {
        
        print("========== НАЧАЛО ИМПОРТА \(year) ==========")
        
        let rugbyMatches = try await RugbyMatches.loadAll(year: year)
        
        print("Всего найдено матчей: \(rugbyMatches.count)")
        
        let result = try await processAndSave(rugbyMatches)
        
        print("========== ИМПОРТ ЗАВЕРШЁН ==========")
        
        return result
    }
    
    private func processAndSave(
        _ rugbyMatches: [RugbyMatch]
    ) async throws -> (loaded: Int, saved: Int, skipped: Int) {

        var saved = 0
        var skipped = 0
        var mappingErrors = 0
        var firebaseErrors = 0

        print("========== НАЧАЛО СОХРАНЕНИЯ ==========")
        print("Получено матчей: \(rugbyMatches.count)")

        for rugbyMatch in rugbyMatches {

            let match: Match

            do {
                match = try MatchMapper.map(rugbyMatch)
            } catch {
                skipped += 1
                mappingErrors += 1

                print("""
                ОШИБКА ПРЕОБРАЗОВАНИЯ:
                \(rugbyMatch.firstTeam) — \(rugbyMatch.secondTeam)
                Турнир: \(rugbyMatch.tournament)
                Причина: \(error.localizedDescription)
                """)

                continue
            }

            do {
                try await FirebaseService.shared.saveMatch(match: match)
                saved += 1

                print("СОХРАНЁН: \(match.homeTeam.name) — \(match.awayTeam.name)")

            } catch {
                skipped += 1
                firebaseErrors += 1

                print("""
                ОШИБКА FIREBASE:
                \(match.homeTeam.name) — \(match.awayTeam.name)
                ID: \(match.id)
                Причина: \(error.localizedDescription)
                """)
            }
        }

        print("""
        ========== ИТОГ ИМПОРТА ==========
        Найдено: \(rugbyMatches.count)
        Сохранено: \(saved)
        Пропущено: \(skipped)
        Ошибки названий/дат/ссылок: \(mappingErrors)
        Ошибки Firebase: \(firebaseErrors)
        =================================
        """)

        let firebaseMatches = try await FirebaseService.shared.fetchMatches()

        print("Всего матчей в Firebase: \(firebaseMatches.count)")

        return (rugbyMatches.count, saved, skipped)
    }

}

