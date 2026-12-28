import SwiftUI

struct TournamentListView: View {
    @StateObject private var viewModel = TournamentsViewModel()

    private let previewTournaments: [Tournament]?

    init(previewTournaments: [Tournament]? = nil) {
        self.previewTournaments = previewTournaments
    }

    private var tournaments: [Tournament] {
        previewTournaments ?? viewModel.tournaments
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.1, blue: 0.25)
                    .ignoresSafeArea()

                if viewModel.isLoading && tournaments.isEmpty {
                    ProgressView("Загружаем турниры...")
                        .foregroundStyle(.white)

                } else if let error = viewModel.errorMessage,
                          tournaments.isEmpty {
                    VStack(spacing: 12) {
                        Text("Не удалось загрузить турниры")
                            .font(.headline)

                        Text(error)
                            .font(.caption)

                        Button("Попробовать снова") {
                            Task {
                                await viewModel.loadTournaments()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding()

                } else if tournaments.isEmpty {
                    Text("Турниров пока нет")
                        .foregroundStyle(.white)

                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(tournaments) { tournament in
                                NavigationLink {
                                    TournamentTablesView(tournament: tournament)
                                } label: {
                                    TournamentRowView(tournament: tournament)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                    .refreshable {
                        if previewTournaments == nil {
                            await viewModel.loadTournaments()
                        }
                    }
                }
            }
            .navigationTitle("Турниры")
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(.dark)
        .task {
            if previewTournaments == nil {
                await viewModel.loadTournaments()
            }
        }
    }
}

#Preview {
    TournamentListView()
}
