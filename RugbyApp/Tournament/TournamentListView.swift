import SwiftUI

struct TournamentListView: View {
    @StateObject private var viewModel = TournamentsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.1, blue: 0.25)
                    .ignoresSafeArea()

                if viewModel.isLoading && viewModel.tournaments.isEmpty {
                    ProgressView("Загружаем турниры...")
                        .foregroundStyle(.white)

                } else if let error = viewModel.errorMessage,
                          viewModel.tournaments.isEmpty {
                    VStack(spacing: 12) {
                        Text("Не удалось загрузить турниры")
                            .font(.headline)

                        Text(error)
                            .font(.caption)

                        Button("Попробовать снова") {
                            Task {
                                await viewModel.loadFromFirebase()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding()

                } else if viewModel.tournaments.isEmpty {
                    Text("Турниров пока нет")
                        .foregroundStyle(.white)

                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(viewModel.tournaments) { tournament in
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
                        await viewModel.loadFromFirebase()
                    }
                }
            }
            .navigationTitle("Турниры")
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(.dark)
        .task {
            await viewModel.loadFromFirebase()
        }
    }
}

private struct TournamentTablesView: View {
    let tournament: Tournament

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ForEach(tournament.tables, id: \.name) { table in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(table.name)
                            .font(.title3.bold())

                        ForEach(table.rows, id: \.teamName) { row in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("\(row.place). \(row.teamName)")
                                        .font(.headline)

                                    Spacer()

                                    Text("\(row.tablePoints) очков")
                                }

                                Text(
                                    "И \(row.games) · В \(row.wins) · " +
                                    "Н \(row.draws) · П \(row.losses)"
                                )

                                Text(
                                    "+\(row.pointsFor) · −\(row.pointsAgainst) · " +
                                    "РИО \(row.pointsDifference) · Б \(row.bonusPoints)"
                                )
                            }
                            .font(.caption)
                            .padding(.vertical, 6)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
        }
        .background(
            Color(red: 0.05, green: 0.1, blue: 0.25)
                .ignoresSafeArea()
        )
        .foregroundStyle(.white)
        .navigationTitle(tournament.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ContentView()
}
