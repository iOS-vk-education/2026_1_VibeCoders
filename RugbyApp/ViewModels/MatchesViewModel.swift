
import Foundation
import Combine

@MainActor
final class MatchesViewModel: ObservableObject {
    @Published var matches: [Match] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let refreshInterval: TimeInterval = 6 * 60 * 60
    private let lastRefreshKey = "lastSuccessfulRugbyRefresh"
    
    private var refreshTask: Task<Void, Never>?
    
    func loadScreenData() async {
        await loadFromFirebase()
        startBackgroundRefreshIfNeeded()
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
        }
        else {
            shouldRefresh = true
        }
        
        guard shouldRefresh == true else {
            print("Ещё не прошло нужное время")
            return
        }
        
        print("Запускаем фоновое обновление...")
        refreshTask = Task(priority: .background) {
            [weak self] in
            guard let self else { return }
            await self.updateFirebaseFromParser()
            self.refreshTask = nil
        }
        
    }
    
    func loadFromFirebase () async {
        isLoading = true
        errorMessage = nil
        
        defer {
            isLoading = false
        }
        do {
            let allMatches = try await FirebaseService.shared.fetchMatches()
            
            matches = allMatches.filter { match in
                RugbyTournamentFilter.contains(match.tournament)
            }
            
            print("Загружено из Firebase: \(matches.count) матчей")
        } catch {
            errorMessage = error.localizedDescription
            print("Ошибка загрузки матчей из Firebase \(error)")
        }
    }
    
    
    func updateFirebaseFromParser() async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        defer {
            isLoading = false
        }
        
        do {
            let result = try await RugbyImportService.shared.importYear(2026)
            
            matches = try await FirebaseService.shared.fetchMatches()
            
            print("""
            ========== ОБНОВЛЕНИЕ ЗАВЕРШЕНО ==========
            Найдено: \(result.loaded)
            Сохранено: \(result.saved)
            Пропущено: \(result.skipped)
            Всего в Firebase: \(matches.count)
            =========================================
            """)
            
        } catch {
            errorMessage = error.localizedDescription
            print("Ошибка обновления матчей: \(error.localizedDescription)")
        }
    }
    
}
