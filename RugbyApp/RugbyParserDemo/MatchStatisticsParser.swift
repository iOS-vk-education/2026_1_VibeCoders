import Foundation
import SwiftSoup

enum MatchStatisticsParserError: Error {
    case invalidResponse
    case invalidHTML
    case matchNotFound
}

final class MatchStatisticsParser {

    func fetchStatistics(
        from url: URL,
        homeTeamName: String,
        awayTeamName: String
    ) async throws -> Statistics {

        var request = URLRequest(url: url)
        request.timeoutInterval = 20

        request.setValue(
            "Mozilla/5.0",
            forHTTPHeaderField: "User-Agent"
        )

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let response = response as? HTTPURLResponse,
              response.statusCode == 200 else {
            throw MatchStatisticsParserError.invalidResponse
        }

        guard let html = String(data: data, encoding: .utf8) else {
            throw MatchStatisticsParserError.invalidHTML
        }

        return try parse(
            html: html,
            homeTeamName: homeTeamName,
            awayTeamName: awayTeamName
        )
    }

    func parse(
        html: String,
        homeTeamName: String,
        awayTeamName: String
    ) throws -> Statistics {

        let document = try SwiftSoup.parse(html)

        guard try document.select("article#match_single").first() != nil else {
            throw MatchStatisticsParserError.matchNotFound
        }

        let homeKey = normalize(homeTeamName)
        let awayKey = normalize(awayTeamName)

        guard !homeKey.isEmpty, !awayKey.isEmpty else {
            throw MatchStatisticsParserError.matchNotFound
        }

        var home = TeamStatisticsBuilder()
        var away = TeamStatisticsBuilder()

        let events = try document
            .select(".progress .half_item-item")
            .array()

        for event in events {

            let eventType = try event
                .select(".player_mini_card-info span")
                .first()?.text() ?? ""

            let playerName = try event
                .select(".player_mini_card-info p")
                .first()?.text() ?? ""

            let minuteText = try event
                .select(".half_item-num--time")
                .first()?.text() ?? ""

            guard let minute = Int(
                minuteText.filter { $0.isNumber }
            ) else {
                continue
            }

            let logoAlt = try event
                .select(".half_item-team_logo img")
                .first()?.attr("alt") ?? ""

            let eventTeam = normalize(
                logoAlt.replacingOccurrences(
                    of: "Логотип",
                    with: "",
                    options: .caseInsensitive
                )
            )

            let team: EventTeam

            if eventTeam.contains(homeKey) || homeKey.contains(eventTeam) {
                team = .home
            } else if eventTeam.contains(awayKey) || awayKey.contains(eventTeam) {
                team = .away
            } else {
                print("Неизвестная команда в событии: \(logoAlt)")
                continue
            }

            let type = normalize(eventType)

            // Жёлтые карточки
            if type.contains("желтая") || type.contains("yellow") {
                if team == .home {
                    home.yellowCardsCount += 1
                } else {
                    away.yellowCardsCount += 1
                }
                continue
            }

            // Красные карточки
            if type.contains("красная") || type.contains("redcard") {
                if team == .home {
                    home.redCardsCount += 1
                } else {
                    away.redCardsCount += 1
                }
                continue
            }

            // Дроп-гoлы
            if type.contains("дропгол") || type.contains("dropgoal") {
                if team == .home {
                    home.dropGoalsCount += 1
                } else {
                    away.dropGoalsCount += 1
                }
                continue
            }

            guard !playerName.isEmpty else {
                continue
            }

            let surname = playerName
                .split(separator: " ")
                .last
                .map(String.init) ?? playerName

            let scoringEvent = ScoringEvent(
                playerSurname: surname,
                minute: minute
            )

            if type.contains("попытка") {
                if team == .home {
                    home.tries.append(scoringEvent)
                } else {
                    away.tries.append(scoringEvent)
                }

            } else if type.contains("реализация") {
                if team == .home {
                    home.conversions.append(scoringEvent)
                } else {
                    away.conversions.append(scoringEvent)
                }

            } else if type.contains("штрафной") {
                if team == .home {
                    home.penaltyKicks.append(scoringEvent)
                } else {
                    away.penaltyKicks.append(scoringEvent)
                }
            }
        }

        return Statistics(
            home: home.build(),
            away: away.build()
        )
    }

    private func normalize(_ value: String) -> String {
        value
            .lowercased()
            .replacingOccurrences(of: "ё", with: "е")
            .filter { $0.isLetter || $0.isNumber }
    }
}

private enum EventTeam {
    case home
    case away
}

private struct TeamStatisticsBuilder {

    var tries: [ScoringEvent] = []
    var conversions: [ScoringEvent] = []

    var yellowCardsCount = 0
    var redCardsCount = 0
    var dropGoalsCount = 0

    var penaltyKicks: [ScoringEvent] = []

    func build() -> TeamStatistics {
        TeamStatistics(
            tries: tries,
            conversions: conversions,
            yellowCardsCount: yellowCardsCount,
            redCardsCount: redCardsCount,
            dropGoalsCount: dropGoalsCount,
            penaltyKicks: penaltyKicks
        )
    }
}
