
import SwiftUI

struct StatisticsView: View {

    let match: Match

    private var statistics: Statistics {
        match.statistics ?? demoStatistics
    }


    private let demoStatistics = Statistics(
        home: TeamStatistics(
            tries: [
                ScoringEvent(playerSurname: "Иванов", minute: 12),
                ScoringEvent(playerSurname: "Петров", minute: 28),
                ScoringEvent(playerSurname: "Сидоров", minute: 41),
                ScoringEvent(playerSurname: "Иванов", minute: 55),
                ScoringEvent(playerSurname: "Смирнов", minute: 72)
            ],
            conversions: [
                ScoringEvent(playerSurname: "Козлов", minute: 13),
                ScoringEvent(playerSurname: "Козлов", minute: 29),
                ScoringEvent(playerSurname: "Козлов", minute: 42),
                ScoringEvent(playerSurname: "Козлов", minute: 73)
            ],
            yellowCard: 1,
            redCard: 0,
            dropGoals: 0,
            penaltyKick: [
                ScoringEvent(playerSurname: "Козлов", minute: 20),
                ScoringEvent(playerSurname: "Козлов", minute: 60)
            ],
            fifty22: 1
        ),

        away: TeamStatistics(
            tries: [
                ScoringEvent(playerSurname: "Васильев", minute: 18),
                ScoringEvent(playerSurname: "Николаев", minute: 35),
                ScoringEvent(playerSurname: "Орлов", minute: 65),
                ScoringEvent(playerSurname: "Васильев", minute: 78)
            ],
            conversions: [
                ScoringEvent(playerSurname: "Морозов", minute: 19),
                ScoringEvent(playerSurname: "Морозов", minute: 66)
            ],
            yellowCard: 2,
            redCard: 0,
            dropGoals: 1,
            penaltyKick: [
                ScoringEvent(playerSurname: "Морозов", minute: 50)
            ],
            fifty22: 0
        )
    )


    private let backgroundColor = Color(
        red: 0.05,
        green: 0.1,
        blue: 0.25
    )

    private let cardColor = Color.white.opacity(0.08)

    var body: some View {

        ScrollView {
            VStack(spacing: 24) {


                matchHeader


                VStack(spacing: 16) {

                    Text("СТАТИСТИКА МАТЧА")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)

                    statRow(
                        title: "Попытки",
                        home: statistics.home.tries.count,
                        away: statistics.away.tries.count
                    )

                    statRow(
                        title: "Реализации",
                        home: statistics.home.conversions.count,
                        away: statistics.away.conversions.count
                    )

                    statRow(
                        title: "Жёлтые карточки",
                        home: statistics.home.yellowCard,
                        away: statistics.away.yellowCard
                    )

                    statRow(
                        title: "Красные карточки",
                        home: statistics.home.redCard,
                        away: statistics.away.redCard
                    )

                    statRow(
                        title: "Дроп-гoлы",
                        home: statistics.home.dropGoals,
                        away: statistics.away.dropGoals
                    )

                    statRow(
                        title: "Штрафные",
                        home: statistics.home.penaltyKick.count,
                        away: statistics.away.penaltyKick.count
                    )

                    statRow(
                        title: "50:22",
                        home: statistics.home.fifty22,
                        away: statistics.away.fifty22
                    )
                }
                .padding()
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                eventSection(
                    title: "ПОПЫТКИ",
                    homeEvents: statistics.home.tries,
                    awayEvents: statistics.away.tries
                )

                eventSection(
                    title: "РЕАЛИЗАЦИИ",
                    homeEvents: statistics.home.conversions,
                    awayEvents: statistics.away.conversions
                )

                eventSection(
                    title: "ШТРАФНЫЕ",
                    homeEvents: statistics.home.penaltyKick,
                    awayEvents: statistics.away.penaltyKick
                )
            }
            .padding()
        }
        .background(backgroundColor.ignoresSafeArea())
        .navigationTitle("Статистика")
        .navigationBarTitleDisplayMode(.inline)
    }


    private var matchHeader: some View {
        HStack(spacing: 8) {

            VStack(spacing: 8) {
                Image(match.homeTeam.photo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 85, height: 85)

                Text(match.homeTeam.name)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)

            VStack(spacing: 5) {
                Text("\(match.homeScore ?? 0) : \(match.awayScore ?? 0)")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                    .fixedSize()

                Text(match.round)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
            }

            VStack(spacing: 8) {
                Image(match.awayTeam.photo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 85, height: 85)

                Text(match.awayTeam.name)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 12)
    }


    private func statRow(
        title: String,
        home: Int,
        away: Int
    ) -> some View {

        HStack(spacing: 8) {

            Text("\(home)")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)

            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .frame(width: 135)

            Text("\(away)")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 7)
    }


    private func eventSection(
        title: String,
        homeEvents: [ScoringEvent],
        awayEvents: [ScoringEvent]
    ) -> some View {

        VStack(spacing: 14) {

            Text(title)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(.white)

            HStack(alignment: .top, spacing: 12) {

                eventColumn(events: homeEvents)

                Rectangle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 1)

                eventColumn(events: awayEvents)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }


    private func eventColumn(
        events: [ScoringEvent]
    ) -> some View {

        VStack(alignment: .center, spacing: 10) {

            if events.isEmpty {
                Text("Нет событий")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
            } else {
                ForEach(events) { event in

                    HStack(spacing: 5) {

                        Text(event.playerSurname)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white)

                        Spacer(minLength: 2)

                        Text("\(event.minute)′")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.65))
                            .fixedSize()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ContentView()
}
