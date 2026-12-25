
import Foundation

import SwiftSoup


struct RugbyMatch: Identifiable, Codable, Sendable {
    
    struct Score: Codable, Equatable, Sendable {
        let first: Int
        let second: Int
    }
    
    let id: String
    let firstTeam: String
    let secondTeam: String
    let firstLogo: URL
    let secondLogo: URL
    let tournament: String
    let round: String
    let dateText: String
    let score: Score?
}


enum RugbyLoadError: LocalizedError {
    case invalidResponse
    case httpStatus(Int)
    case invalidEncoding
    case changedMarkup
    
    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "The server did not return an HTTP response."
        case .httpStatus(let code): return "The server returned HTTP \(code)."
        case .invalidEncoding: return "The response is not UTF-8 HTML."
        case .changedMarkup: return "The match list is missing or its markup has changed."
        }
    }
}

enum RugbyMatches {
    
    static let source = URL(string: "https://rugby.ru/matches/")!
    static func load() async throws -> [RugbyMatch] {
        var request = URLRequest(url: source)
        request.timeoutInterval = 20
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let response = response as? HTTPURLResponse else {
            throw RugbyLoadError.invalidResponse
        }
        guard (200..<300).contains(response.statusCode) else {
            throw RugbyLoadError.httpStatus(response.statusCode)
        }
        guard let html = String(data: data, encoding: .utf8) else {
            throw RugbyLoadError.invalidEncoding
        }
        return try parse(html)
    }
    
    static func parse(_ html: String) throws -> [RugbyMatch] {
        let document = try SwiftSoup.parse(html, source.absoluteString)
        let cards = try document.select("#matches_list > .matches-item .match_preview")
        guard !cards.isEmpty() else { throw RugbyLoadError.changedMarkup }
        var matches: [RugbyMatch] = []
        var ids = Set<String>()
        for card in cards {
            let teams = try card.select(".match-row:first-child > .match-team")
            let details = try card.select(".match_preview--params > li")
            guard teams.size() == 2, details.size() >= 2,
                  let link = try card.select("a.match_preview-link[href]").first(),
                  let date = try card.select(".match_preview-tournament > div > span").first()
                    else { throw RugbyLoadError.changedMarkup }
            
            let id = try link.absUrl("href")
            let firstTeam = try teams[0].select("span").text()
            let secondTeam = try teams[1].select("span").text()
            let tournament = try details[0].text()
            let round = try details[1].text()
            let dateText = try date.text()
            guard !id.isEmpty, ids.insert(id).inserted,
                  !firstTeam.isEmpty, !secondTeam.isEmpty, !tournament.isEmpty,
                  !round.isEmpty, !dateText.isEmpty,
                  let firstLogo = try logo(in: teams[0]),
                  let secondLogo = try logo(in: teams[1])
                    else { throw RugbyLoadError.changedMarkup }
            
            let parts = try card.select(".match-time > time > span")
            var score: RugbyMatch.Score?
            if parts.size() == 3,
               try parts[1].text() == "-",
               let first = Int(try parts[0].text()),
               let second = Int(try parts[2].text()), first >= 0, second >= 0 {
                score = .init(first: first, second: second)
            }
            matches.append(RugbyMatch(
                id: id, firstTeam: firstTeam, secondTeam: secondTeam,
                firstLogo: firstLogo, secondLogo: secondLogo,
                tournament: tournament, round: round, dateText: dateText, score: score
            ))
        }
        return matches
    }
    
    private static func logo(in team: Element) throws -> URL? {
        guard let image = try team.select("img[src]").first() else { return nil }
        return URL(string: try image.absUrl("src"))
    }
}
