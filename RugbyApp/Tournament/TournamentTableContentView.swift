import SwiftUI

struct TournamentTableContentView: View {

    let table: TournamentTable

    private let backgroundColor = Color(
        red: 0.09,
        green: 0.16,
        blue: 0.29
    )

    private var sortedRows: [TournamentTeamData] {
        table.rows.sorted { $0.place < $1.place }
    }

    var body: some View {
        GeometryReader { geometry in

            let scale = min(
                max(geometry.size.width / 390, 0.85),
                1.08
            )

            let placeWidth = 28 * scale
            let gamesWidth = 32 * scale
            let winsWidth = 32 * scale
            let lossesWidth = 32 * scale
            let differenceWidth = 43 * scale
            let bonusWidth = 30 * scale
            let pointsWidth = 38 * scale

            let fixedWidth =
                placeWidth +
                gamesWidth +
                winsWidth +
                lossesWidth +
                differenceWidth +
                bonusWidth +
                pointsWidth

            let teamWidth = max(
                85 * scale,
                geometry.size.width - fixedWidth
            )

            VStack(spacing: 0) {

                header(
                    placeWidth: placeWidth,
                    teamWidth: teamWidth,
                    gamesWidth: gamesWidth,
                    winsWidth: winsWidth,
                    lossesWidth: lossesWidth,
                    differenceWidth: differenceWidth,
                    bonusWidth: bonusWidth,
                    pointsWidth: pointsWidth,
                    scale: scale
                )

                Rectangle()
                    .fill(Color.white.opacity(0.13))
                    .frame(height: 1)

                ForEach(sortedRows, id: \.teamName) { row in

                    teamRow(
                        row,
                        placeWidth: placeWidth,
                        teamWidth: teamWidth,
                        gamesWidth: gamesWidth,
                        winsWidth: winsWidth,
                        lossesWidth: lossesWidth,
                        differenceWidth: differenceWidth,
                        bonusWidth: bonusWidth,
                        pointsWidth: pointsWidth,
                        scale: scale
                    )

                    if row.teamName != sortedRows.last?.teamName {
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
        .frame(height: CGFloat(table.rows.count) * 60 + 42)
        .padding(.horizontal, 12)
    }


    private func header(
        placeWidth: CGFloat,
        teamWidth: CGFloat,
        gamesWidth: CGFloat,
        winsWidth: CGFloat,
        lossesWidth: CGFloat,
        differenceWidth: CGFloat,
        bonusWidth: CGFloat,
        pointsWidth: CGFloat,
        scale: CGFloat
    ) -> some View {

        HStack(spacing: 0) {

            headerCell("М", width: placeWidth, scale: scale)

            Text("КОМАНДА")
                .font(.system(
                    size: 10 * scale,
                    weight: .bold
                ))
                .foregroundStyle(.white.opacity(0.6))
                .frame(
                    width: teamWidth,
                    alignment: .leading
                )

            headerCell("И", width: gamesWidth, scale: scale)
            headerCell("В", width: winsWidth, scale: scale)
            headerCell("П", width: lossesWidth, scale: scale)
            headerCell("Р/О", width: differenceWidth, scale: scale)
            headerCell("Б", width: bonusWidth, scale: scale)
            headerCell("О", width: pointsWidth, scale: scale)
        }
        .frame(height: 42)
        .padding(.horizontal, 5)
    }


    private func teamRow(
        _ row: TournamentTeamData,
        placeWidth: CGFloat,
        teamWidth: CGFloat,
        gamesWidth: CGFloat,
        winsWidth: CGFloat,
        lossesWidth: CGFloat,
        differenceWidth: CGFloat,
        bonusWidth: CGFloat,
        pointsWidth: CGFloat,
        scale: CGFloat
    ) -> some View {

        HStack(spacing: 0) {

            Text("\(row.place)")
                .font(.system(
                    size: 14 * scale,
                    weight: .heavy
                ))
                .foregroundStyle(placeColor(row.place))
                .frame(width: placeWidth)

            HStack(spacing: 5 * scale) {

                teamLogo(
                    for: row.teamName,
                    size: 40 * scale
                )

                Text(row.teamName)
                    .font(.system(
                        size: 14 * scale,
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

            valueCell(
                "\(row.games)",
                width: gamesWidth,
                scale: scale
            )

            valueCell(
                "\(row.wins)",
                width: winsWidth,
                scale: scale,
                color: Color(red: 0.35, green: 0.85, blue: 0.48),
                bold: true
            )

            valueCell(
                "\(row.losses)",
                width: lossesWidth,
                scale: scale,
                color: Color(red: 1.0, green: 0.38, blue: 0.38),
                bold: true
            )

            valueCell(
                row.pointsDifference > 0
                    ? "+\(row.pointsDifference)"
                    : "\(row.pointsDifference)",
                width: differenceWidth,
                scale: scale,
                color: row.pointsDifference >= 0
                    ? Color(red: 0.35, green: 0.85, blue: 0.48)
                    : Color(red: 1.0, green: 0.38, blue: 0.38),
                bold: true
            )

            valueCell(
                "\(row.bonusPoints)",
                width: bonusWidth,
                scale: scale
            )

            Text("\(row.tablePoints)")
                .font(.system(
                    size: 14 * scale,
                    weight: .heavy
                ))
                .foregroundStyle(
                    Color(red: 0.45, green: 0.78, blue: 1)
                )
                .frame(width: pointsWidth)
        }
        .padding(.horizontal, 5)
        .frame(height: 60)
    }


    private func placeColor(_ place: Int) -> Color {

        switch place {
        case 1:
            return Color(
                red: 1.0,
                green: 0.78,
                blue: 0.36
            )

        case 2:
            return Color(
                red: 0.78,
                green: 0.82,
                blue: 0.88
            )

        case 3:
            return Color(
                red: 0.80,
                green: 0.48,
                blue: 0.30
            )

        default:
            return .white.opacity(0.85)
        }
    }

    private func headerCell(
        _ title: String,
        width: CGFloat,
        scale: CGFloat
    ) -> some View {

        Text(title)
            .font(.system(
                size: 10 * scale,
                weight: .bold
            ))
            .foregroundStyle(.white.opacity(0.6))
            .frame(width: width)
    }

    private func valueCell(
        _ value: String,
        width: CGFloat,
        scale: CGFloat,
        color: Color = .white.opacity(0.9),
        bold: Bool = false
    ) -> some View {

        Text(value)
            .font(.system(
                size: 12 * scale,
                weight: bold ? .bold : .medium
            ))
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .frame(width: width)
    }


    private func teamLogo(
        for name: String,
        size: CGFloat
    ) -> some View {

        Group {
            if let team = TournamentTeamMapper.team(for: name) {

                Image(team.photo)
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
}
