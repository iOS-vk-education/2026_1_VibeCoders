import SwiftUI

struct TournamentListView: View {
    @StateObject private var viewModel = TournamentsViewModel()

    ///тест
    private let previewTournaments: [Tournament]?

    init(previewTournaments: [Tournament]? = nil) {
        self.previewTournaments = previewTournaments
    }

    private var tournaments: [Tournament] {
        previewTournaments ?? viewModel.tournaments
    }

    ///убрать после добавления парсера
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.1, blue: 0.25)
                    .ignoresSafeArea()

                //if viewModel.isLoading && viewModel.tournaments.isEmpty {
                if viewModel.isLoading && tournaments.isEmpty {
                    ProgressView("Загружаем турниры...")
                        .foregroundStyle(.white)

                } else if let error = viewModel.errorMessage,
                          tournaments.isEmpty {
                    // viewModel.tournaments.isEmpty {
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

                // } else if viewModel.tournaments.isEmpty {
                } else if tournaments.isEmpty {
                    Text("Турниров пока нет")
                        .foregroundStyle(.white)

                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            // ForEach(viewModel.tournaments) { tournament in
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
                            await viewModel.loadFromFirebase()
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
                await viewModel.loadFromFirebase()
            }
            //await viewModel.loadFromFirebase()
        }
    }
}

private struct TournamentTablesView: View {
    let tournament: Tournament

    var body: some View {
        ScrollView {
            VStack(spacing: 26) {
                Text(tournament.name)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)

                ForEach(tournament.tables, id: \.name) { table in
                    VStack(spacing: 10) {
                        Text(table.name)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .multilineTextAlignment(.center)

                        if table.rows.isEmpty {
                            Text("В таблице пока нет команд")
                                .foregroundStyle(.white.opacity(0.7))
                                .frame(maxWidth: .infinity)
                                .multilineTextAlignment(.center)
                        } else {
                            TournamentTableContentView(table: table)
                        }
                    }
                }
            }
            .padding(.vertical, 20)
        }
        .background(
            Color(red: 0.05, green: 0.1, blue: 0.25)
                .ignoresSafeArea()
        )
        .navigationTitle("Таблицы")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct TournamentTableContentView: View {
    let table: TournamentTable

    var body: some View {
        VStack(spacing: 0) {
            header

            ForEach(
                table.rows.sorted(by: { $0.place < $1.place }),
                id: \.teamName
            ) { row in
                teamRow(row)
            }
        }
        .background(Color.white.opacity(0.1))
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.horizontal, 4)
    }

    private var header: some View {
        HStack(spacing: 0) {
            cell("М", width: 20)
            cell("Команда", width: 128)
            cell("И", width: 22)
            cell("В", width: 22)
            cell("Н", width: 22)
            cell("П", width: 22)
            cell("+", width: 27)
            cell("−", width: 27)
            cell("РИО", width: 36)
            cell("Б", width: 22)
            cell("О", width: 27)
        }
        .font(.system(size: 9, weight: .bold))
        .foregroundStyle(.white.opacity(0.7))
    }

    private func teamRow(_ row: TournamentTeamData) -> some View {
        HStack(spacing: 0) {
            cell("\(row.place)", width: 20)
            teamCell(row.teamName)
            cell("\(row.games)", width: 22)
            cell("\(row.wins)", width: 22)
            cell("\(row.draws)", width: 22)
            cell("\(row.losses)", width: 22)
            cell("\(row.pointsFor)", width: 27)
            cell("\(row.pointsAgainst)", width: 27)
            cell("\(row.pointsDifference)", width: 36)
            cell("\(row.bonusPoints)", width: 22)
            cell("\(row.tablePoints)", width: 27)
        }
        .font(.system(size: 10))
        .foregroundStyle(.white)
    }

    private func teamCell(_ name: String) -> some View {
        Text(name)
            .lineLimit(2)
            .multilineTextAlignment(.center)
            .frame(width: 128, height: 38, alignment: .center)
            .border(Color.white.opacity(0.25), width: 0.5)
    }

    private func cell(
        _ text: String,
        width: CGFloat,
        alignment: Alignment = .center
    ) -> some View {
        Text(text)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .frame(width: width, height: 38, alignment: alignment)
            .border(Color.white.opacity(0.25), width: 0.5)
    }
}

#Preview {
    ContentView()
}
