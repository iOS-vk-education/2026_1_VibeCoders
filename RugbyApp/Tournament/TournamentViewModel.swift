import Foundation
import Combine

@MainActor
final class TournamentsViewModel: ObservableObject {
    @Published var tournaments: [Tournament] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    func loadTournaments() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        var loaded: [Tournament] = []

        for source in TournamentSource.all {
            do {
                let tournament = try await RugbyTournaments.load(source)
                loaded.append(tournament)
            } catch {
                print("Ошибка загрузки \(source.name): \(error)")
                errorMessage = error.localizedDescription
            }
        }

        tournaments = loaded
    }
//    func loadFromFirebase() async {
//        isLoading = true
//        errorMessage = nil
//
//        defer {
//            isLoading = false
//        }
//
//        do {
//            tournaments = try await FirebaseService.shared.fetchTournaments()
//        } catch {
//            errorMessage = error.localizedDescription
//        }
//    }
}
