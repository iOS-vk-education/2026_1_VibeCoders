import Foundation
import SwiftSoup



enum RugbyTournaments {
    
    enum LoadError: Error {
        case invalidResponse
        case invalidEncoding
        case tableNotFound
        case emptyTable
        case invalidRow
    }

    
    static func load(_ source: TournamentSource) async throws -> Tournament {
        let (data, response) = try await URLSession.shared.data(from: source.url)

        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw LoadError.invalidResponse
        }

        guard let html = String(data: data, encoding: .utf8) else {
            throw LoadError.invalidEncoding
        }

        let table = try parse(html, source: source)

        return Tournament(
            id: source.url.lastPathComponent,
            name: source.name,
            sourceURL: source.url.absoluteString,
            tables: [table]
        )
    }

    
    static func parse(_ html: String, source: TournamentSource) throws -> TournamentTable {
        let document = try SwiftSoup.parse(html, source.url.absoluteString)
        let titles = try document.select(".game_table-title")
        let targetName = source.tableName

        for title in titles {
            let name = try title.select("h3").text()
            guard name == targetName else { continue }

            guard let block = try title.nextElementSibling(),
                  block.hasClass("game_table") else {
                throw LoadError.tableNotFound
            }

            let rows = try block.select("table.table > tbody > tr")
            guard rows.size() > 0 else {
                throw LoadError.emptyTable
            }

            var teams: [TournamentTeamData] = []

            for row in rows {
                let team = try parseRow(row)
                teams.append(team)
            }

            return TournamentTable(name: name, rows: teams)
        }

        throw LoadError.tableNotFound
    }

    private static func parseRow(_ row: Element) throws -> TournamentTeamData {
        let cells = try row.select("td")
        guard cells.size() == 11 || cells.size() == 12 else {
            throw LoadError.invalidRow
        }

        let teamName = try cells[1].select(".team_card p").text()
        guard !teamName.isEmpty else {
            throw LoadError.invalidRow
        }

        func number(_ index: Int) throws -> Int {
            let text = try cells[index].text()
            guard let value = Int(text) else {
                throw LoadError.invalidRow
            }
            return value
        }

        return try TournamentTeamData(
            place: number(0),
            teamName: teamName,
            games: number(2),
            wins: number(3),
            draws: number(4),
            losses: number(5),
            pointsFor: number(6),
            pointsAgainst: number(7),
            bonusPoints: number(9),
            tablePoints: number(10)
        )
    }
}
