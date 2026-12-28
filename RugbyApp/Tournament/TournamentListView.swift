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

    private let backgroundColor = Color(
        red: 0.09,
        green: 0.16,
        blue: 0.29
    )

    var body: some View {
        GeometryReader { geometry in

            let scale = min(
                max(geometry.size.width / 390, 0.82),
                1.15
            )

            let placeWidth: CGFloat = 24 * scale
            let gamesWidth: CGFloat = 31 * scale
            let winsWidth: CGFloat = 31 * scale
            let differenceWidth: CGFloat = 43 * scale
            let bonusWidth: CGFloat = 31 * scale
            let pointsWidth: CGFloat = 35 * scale

            let teamWidth = max(
                85 * scale,
                geometry.size.width
                - placeWidth
                - gamesWidth
                - winsWidth
                - differenceWidth
                - bonusWidth
                - pointsWidth
            )

            VStack(spacing: 0) {

                header(
                    placeWidth: placeWidth,
                    teamWidth: teamWidth,
                    gamesWidth: gamesWidth,
                    winsWidth: winsWidth,
                    differenceWidth: differenceWidth,
                    bonusWidth: bonusWidth,
                    pointsWidth: pointsWidth,
                    scale: scale
                )

                Rectangle()
                    .fill(Color.white.opacity(0.13))
                    .frame(height: 1)

                ForEach(
                    table.rows.sorted(by: { $0.place < $1.place }),
                    id: \.teamName
                ) { row in

                    teamRow(
                        row,
                        placeWidth: placeWidth,
                        teamWidth: teamWidth,
                        gamesWidth: gamesWidth,
                        winsWidth: winsWidth,
                        differenceWidth: differenceWidth,
                        bonusWidth: bonusWidth,
                        pointsWidth: pointsWidth,
                        scale: scale
                    )

                    if row.teamName != table.rows
                        .sorted(by: { $0.place < $1.place })
                        .last?.teamName {

                        Rectangle()
                            .fill(Color.white.opacity(0.07))
                            .frame(height: 1)
                    }
                }
            }
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        Color.white.opacity(0.08),
                        lineWidth: 1
                    )
            }
        }
        .frame(height: CGFloat(table.rows.count) * 55 + 42)
        .padding(.horizontal, 12)
    }

    // MARK: - Header

    private func header(
        placeWidth: CGFloat,
        teamWidth: CGFloat,
        gamesWidth: CGFloat,
        winsWidth: CGFloat,
        differenceWidth: CGFloat,
        bonusWidth: CGFloat,
        pointsWidth: CGFloat,
        scale: CGFloat
    ) -> some View {

        HStack(spacing: 0) {

            headerCell("М", width: placeWidth)

            Text("КОМАНДА")
                .font(.system(
                    size: 9 * scale,
                    weight: .bold
                ))
                .foregroundStyle(.white.opacity(0.55))
                .frame(
                    width: teamWidth,
                    alignment: .leading
                )

            headerCell("И", width: gamesWidth)
            headerCell("В", width: winsWidth)
            headerCell("Р/О", width: differenceWidth)
            headerCell("Б", width: bonusWidth)
            headerCell("О", width: pointsWidth)
        }
        .frame(height: 42)
        .padding(.horizontal, 5)
    }

    // MARK: - Team row

    private func teamRow(
        _ row: TournamentTeamData,
        placeWidth: CGFloat,
        teamWidth: CGFloat,
        gamesWidth: CGFloat,
        winsWidth: CGFloat,
        differenceWidth: CGFloat,
        bonusWidth: CGFloat,
        pointsWidth: CGFloat,
        scale: CGFloat
    ) -> some View {

        HStack(spacing: 0) {

            // Место

            Text("\(row.place)")
                .font(.system(
                    size: 13 * scale,
                    weight: .bold
                ))
                .foregroundStyle(
                    row.place == 1
                    ? Color(red: 1, green: 0.78, blue: 0.36)
                    : .white.opacity(0.8)
                )
                .frame(width: placeWidth)

            // Команда и герб

            HStack(spacing: 6 * scale) {

                teamLogo(
                    for: row.teamName,
                    size: 50 * scale
                )

                Text(row.teamName)
                    .font(.system(
                        size: 40 * scale,
                        weight: .semibold
                    ))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
                    .multilineTextAlignment(.leading)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
            }
            .frame(width: teamWidth, alignment: .leading)

            // Сыгранные игры

            valueCell(
                "\(row.games)",
                width: gamesWidth,
                scale: scale
            )

            // Выигрыши

            valueCell(
                "\(row.wins)",
                width: winsWidth,
                scale: scale
            )

            // Разница очков

            valueCell(
                row.pointsDifference > 0
                ? "+\(row.pointsDifference)"
                : "\(row.pointsDifference)",
                width: differenceWidth,
                scale: scale
            )

            // Бонусные очки

            valueCell(
                "\(row.bonusPoints)",
                width: bonusWidth,
                scale: scale
            )

            // Турнирные очки

            Text("\(row.tablePoints)")
                .font(.system(
                    size: 13 * scale,
                    weight: .heavy
                ))
                .foregroundStyle(
                    Color(red: 0.45, green: 0.78, blue: 1)
                )
                .frame(width: pointsWidth)
        }
        .padding(.horizontal, 5)
        .frame(height: 55)
    }

    // MARK: - Cells

    private func headerCell(
        _ title: String,
        width: CGFloat
    ) -> some View {

        Text(title)
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(.white.opacity(0.55))
            .frame(width: width)
    }

    private func valueCell(
        _ value: String,
        width: CGFloat,
        scale: CGFloat
    ) -> some View {

        Text(value)
            .font(.system(
                size: 10 * scale,
                weight: .medium
            ))
            .foregroundStyle(.white.opacity(0.9))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: width)
    }

    // MARK: - Team logo

    private func teamLogo(
        for teamName: String,
        size: CGFloat
    ) -> some View {

        Group {
            if let assetName = teamLogoAssetName(
                for: teamName
            ) {

                Image(assetName)
                    .resizable()
                    .scaledToFit()

            } else {

                Image(systemName: "shield.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.white.opacity(0.35))
                    .padding(4)
            }
        }
        .frame(width: size, height: size)
        .padding(2)
    }

    // MARK: - Logo assets

    private func teamLogoAssetName(
        for name: String
    ) -> String? {

        switch name.lowercased() {

        case "Динамо":
            return "Dinamo"

        case "Стрела", "стрела":
            return "Strela"

        case "Енисей-СТМ", "енисей":
            return "Enisej"

        case "Красный яр":
            return "KrasnyYar"

        case "Кубань":
            return "Kuban"

        case "ВВА":
            return "VVA"

        case "Липецк":
            return "Lipeck"

        case "Таганрог":
            return "Taganrog"

        case "Застава-7":
            return "Zastava"

        default:
            return nil
        }
    }
}


#Preview {
    TournamentListView()
}
