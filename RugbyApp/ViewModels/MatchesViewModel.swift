
import Foundation
import Combine

@MainActor
final class MatchesViewModel: ObservableObject {

    @Published var matches: [Match] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let refreshInterval: TimeInterval = 6 * 60 * 60
    private let lastRefreshKey = "lastSuccessfulRugbyRefresh"

    private let statisticsLastRefreshKey =
        "lastSuccessfulRugbyStatisticsRefresh"

    private var statisticsRefreshTask: Task<Void, Never>?

    private var refreshTask: Task<Void, Never>?

    func loadScreenData() async {

        loadFromCache()

        await loadFromFirebase()

        startBackgroundRefreshIfNeeded()
        
        startStatisticsRefreshIfNeeded()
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
    
    private func startStatisticsRefreshIfNeeded() {
        guard statisticsRefreshTask == nil else {
            return
        }

        let lastRefresh = UserDefaults.standard.object(
            forKey: statisticsLastRefreshKey
        ) as? Date

        if let lastRefresh,
           Date().timeIntervalSince(lastRefresh) < refreshInterval {
            print("Статистика обновлялась менее 6 часов назад")
            return
        }

        print("Запускаем обновление статистики")

        statisticsRefreshTask = Task(priority: .background) {
            defer {
                statisticsRefreshTask = nil
            }

            do {
                try await RugbyStatisticsImporter.shared.import2026Statistics()

                UserDefaults.standard.set(
                    Date(),
                    forKey: statisticsLastRefreshKey
                )

                print("Дата успешного обновления статистики сохранена")

            } catch {
                print("Ошибка обновления статистики: \(error)")
            }
        }
    }

    func updateFirebaseFromParser() async {

        guard !isLoading else { return }

        isLoading = true

        defer {
            isLoading = false
        }

        do {

            let firebaseMatches = try await FirebaseService.shared.fetchMatches()

            let filteredMatches = firebaseMatches.filter {
                RugbyTournamentFilter.contains($0.tournament)
            }

            matches = filteredMatches

            try LocalMatchesCache.shared.save(matches)

            UserDefaults.standard.set(
                Date(),
                forKey: lastRefreshKey
            )

            errorMessage = nil

            print("Обновление завершено. Всего матчей: \(matches.count)")

        } catch {

            print("Ошибка обновления: \(error.localizedDescription)")

            if matches.isEmpty {
                errorMessage = error.localizedDescription
            }
        }
    }
}
