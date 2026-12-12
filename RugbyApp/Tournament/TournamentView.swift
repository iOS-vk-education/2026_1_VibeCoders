import SwiftUI

struct TournamentView: View {
    @StateObject private var viewModel = MatchesViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.1, blue: 0.25)
                    .ignoresSafeArea()
            }
        }
    }
}


#Preview {
    ContentView()
}
