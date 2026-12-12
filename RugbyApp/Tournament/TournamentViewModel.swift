import Foundation
import Combine

@MainActor
final class TournamentsViewModel: ObservableObject {
    @Published var tournaments: [Tournament] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func loadFromFirebase() async {
        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            tournaments = try await FirebaseService.shared.fetchTournaments()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
