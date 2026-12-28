
import Foundation
import Combine

enum StatisticsImportError: LocalizedError {
    case noMatches
    case incompleteImport(saved: Int, failed: Int)

    var errorDescription: String? {
        switch self {
        case .noMatches:
            return "Не найдены матчи для загрузки статистики"

        case let .incompleteImport(saved, failed):
            return """
            Импорт статистики завершился не полностью.
            Сохранено: \(saved), ошибок: \(failed).
            """
        }
    }
}

enum MatchImportError: LocalizedError {
    case mappingFailed

    var errorDescription: String? {
        switch self {
        case .mappingFailed:
            return "Не удалось преобразовать некоторые матчи."
        }
    }
}

@MainActor
final class MatchesViewModel: ObservableObject {

    @Published var matches: [Match] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isFilterPresented = false
    
    
    private let refreshInterval: TimeInterval = 6 * 60 * 60
    private let lastRefreshKey = "lastSuccessfulRugbyRefresh"

    private let statisticsLastRefreshKey =
        "lastSuccessfulRugbyStatisticsRefresh"
    private var filterViewModelCancellable: AnyCancellable?

    private var statisticsRefreshTask: Task<Void, Never>?

    private var refreshTask: Task<Void, Never>?
    
    @Published var filterViewModel: MatchFilterViewModel
    
    @Published var selectedMatch: Match?
    @Published var selectedStatistics: Statistics?
    @Published var isStatisticsPresented = false
    @Published var statisticsError: String?

    @Published var isLoadingStatistics = false
    @Published var loadingStatisticsMatchID: String?
    func openStatistics(for match: Match) async {

        guard !isLoadingStatistics else {
            return
        }

        isLoadingStatistics = true
        loadingStatisticsMatchID = match.id

        defer {
            isLoadingStatistics = false
            loadingStatisticsMatchID = nil
        }

        do {
            print("Загружаем статистику матча: \(match.id)")

            let statistics = try await FirebaseService.shared
                .fetchMatchStatistics(matchId: match.id)

            guard let statistics, statistics.hasRealData else {
                print("У матча \(match.id) нет реальной статистики")
                return
            }

            selectedMatch = match
            selectedStatistics = statistics
            isStatisticsPresented = true

        } catch {
            statisticsError = error.localizedDescription
            print("Ошибка загрузки статистики: \(error)")
        }
    }
    
    init() {
        self.matches = []
        self.filterViewModel = MatchFilterViewModel(matches: [])
        filterViewModelCancellable = filterViewModel.objectWillChange
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
    }
    
    func updateMatches(_ matches: [Match]) {
        self.matches = matches
        filterViewModel.updateMatches(matches)
    }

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
                let filteredMatches = cachedMatches.filter {
                    RugbyTournamentFilter.contains($0.tournament)
                }
                updateMatches(filteredMatches)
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

            updateMatches(filteredMatches)
            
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

                try Task.checkCancellation()

                UserDefaults.standard.set(
                    Date(),
                    forKey: statisticsLastRefreshKey
                )

                print("Дата успешного обновления статистики сохранена")

            } catch {
                print("""
                ❌ Обновление статистики не завершено.
                Дата последнего успешного обновления не изменена.
                Причина: \(error.localizedDescription)
                """)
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
                print("========== ОБНОВЛЕНИЕ МАТЧЕЙ ==========")
                print("Начинаем парсинг за последние 7 дней")

                let rugbyMatches = try await RugbyMatches.loadLast(days: 7)

                print("Получено матчей с rugby.ru: \(rugbyMatches.count)")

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

                let filteredMatches = firebaseMatches.filter {
                    RugbyTournamentFilter.contains($0.tournament)
                }

                updateMatches(filteredMatches)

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
