//import Foundation
//import SwiftSoup
//
//struct StandingsTable: Identifiable, Codable, Sendable {
//    let id: String
//    let title: String
//    let rows: [StandingsRow]
//}
//
//struct StandingsRow: Identifiable, Codable, Sendable {
//    let id: String
//    let place: Int
//    let teamName: String
//    let teamURL: URL?
//    let logoURL: URL?
//    let games: Int
//    let wins: Int
//    let draws: Int
//    let losses: Int
//    let pointsScored: Int
//    let pointsConceded: Int
//    let pointsDifference: Int
//    let attackBonus: Int
//    let defenseBonus: Int
//    let points: Int
//
//    var totalBonus: Int {
//        attackBonus + defenseBonus
//    }
//}
//
//enum StandingsLoadError: LocalizedError {
//    case invalidResponse
//    case httpStatus(Int)
//    case invalidEncoding
//    case changedMarkup
//
//    var errorDescription: String? {
//        switch self {
//        case .invalidResponse:
//            return "The server did not return an HTTP response."
//        case .httpStatus(let code):
//            return "The server returned HTTP \(code)."
//        case .invalidEncoding:
//            return "The response is not UTF-8 HTML."
//        case .changedMarkup:
//            return "The standings table is missing or its markup has changed."
//        }
//    }
//}
//
//enum RugbyStandings {
//
//    static let source = URL(string: "https://rugger.info/tables/rpl/2026")!
//
//    static func load() async throws -> [StandingsTable] {
//        var request = URLRequest(url: source)
//        request.timeoutInterval = 20
//
//        let (data, response) = try await URLSession.shared.data(for: request)
//
//        guard let response = response as? HTTPURLResponse else {
//            throw StandingsLoadError.invalidResponse
//        }
//        guard (200..<300).contains(response.statusCode) else {
//            throw StandingsLoadError.httpStatus(response.statusCode)
//        }
//        guard let html = String(data: data, encoding: .utf8) else {
//            throw StandingsLoadError.invalidEncoding
//        }
//
//        return try parse(html)
//    }
//
//    static func parse(_ html: String) throws -> [StandingsTable] {
//        let document = try SwiftSoup.parse(html, source.absoluteString)
//        let tableElements = try document.select("table.comp-standing")
//        guard !tableElements.isEmpty() else {
//            throw StandingsLoadError.changedMarkup
//        }
//
//        var tables: [StandingsTable] = []
//
//        for (tableIndex, table) in tableElements.enumerated() {
//            let rawCaption = try table.select("caption").first()?.text()
//                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
//            let title = cleanTableTitle(rawCaption, fallbackIndex: tableIndex)
//
//            let rowElements = try table.select("tbody > tr.comp-standing__row")
//            var rows: [StandingsRow] = []
//
//            for row in rowElements {
//                let placeText = try row.select("td.col-num").text()
//                guard let place = Int(placeText.trimmingCharacters(in: .whitespacesAndNewlines)) else {
//                    continue
//                }
//
//                guard let teamCell = try row.select("th.col-team").first(),
//                      let teamLink = try teamCell.select("a").first() else {
//                    throw StandingsLoadError.changedMarkup
//                }
//
//                let teamName = try teamLink.text().trimmingCharacters(in: .whitespacesAndNewlines)
//                guard !teamName.isEmpty else {
//                    throw StandingsLoadError.changedMarkup
//                }
//
//                let teamURLString = try teamLink.absUrl("href")
//                let teamURL = teamURLString.isEmpty ? nil : URL(string: teamURLString)
//
//                let logoURL: URL?
//                if let img = try teamCell.select("img[src]").first() {
//                    let src = try img.absUrl("src")
//                    logoURL = src.isEmpty ? nil : URL(string: src)
//                } else {
//                    logoURL = nil
//                }
//
//                let games = parseStatInt(try row.select("td.col-games").text())
//                let wins = parseStatInt(try row.select("td.col-win").text())
//                let draws = parseStatInt(try row.select("td.col-draw").text())
//                let losses = parseStatInt(try row.select("td.col-loss").text())
//
//                let rioText = try row.select("td.col-rio").text()
//                let (scored, conceded, diff) = parsePointsDifference(rioText)
//
//                let attackBonus = parseStatInt(try row.select("td.col-b1").text())
//                let defenseBonus = parseStatInt(try row.select("td.col-b2").text())
//                let points = parseStatInt(try row.select("td.col-points").text())
//
//                let rowId = "\(tableIndex)-\(place)-\(teamName)"
//
//                rows.append(
//                    StandingsRow(
//                        id: rowId,
//                        place: place,
//                        teamName: teamName,
//                        teamURL: teamURL,
//                        logoURL: logoURL,
//                        games: games,
//                        wins: wins,
//                        draws: draws,
//                        losses: losses,
//                        pointsScored: scored,
//                        pointsConceded: conceded,
//                        pointsDifference: diff,
//                        attackBonus: attackBonus,
//                        defenseBonus: defenseBonus,
//                        points: points
//                    )
//                )
//            }
//
//            if !rows.isEmpty {
//                tables.append(
//                    StandingsTable(
//                        id: "\(tableIndex)-\(title)",
//                        title: title,
//                        rows: rows
//                    )
//                )
//            }
//        }
//
//        guard !tables.isEmpty else {
//            throw StandingsLoadError.changedMarkup
//        }
//
//        return tables
//    }
//
//    private static func cleanTableTitle(_ raw: String, fallbackIndex: Int) -> String {
//        guard !raw.isEmpty else {
//            return "Таблица \(fallbackIndex + 1)"
//        }
//        if let range = raw.range(of: ": ") {
//            let trimmed = String(raw[range.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
//            if !trimmed.isEmpty {
//                return trimmed
//            }
//        }
//        return raw
//    }
//
//    private static func parseStatInt(_ text: String) -> Int {
//        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
//        return Int(trimmed) ?? 0
//    }
//
//    private static func parsePointsDifference(_ text: String) -> (scored: Int, conceded: Int, diff: Int) {
//        let mainPart = text
//            .trimmingCharacters(in: .whitespacesAndNewlines)
//            .split(separator: " ")
//            .first
//            .map(String.init) ?? ""
//
//        let parts = mainPart.split(separator: "-")
//        guard parts.count == 2,
//              let scored = Int(parts[0]),
//              let conceded = Int(parts[1]) else {
//            return (0, 0, 0)
//        }
//        return (scored, conceded, scored - conceded)
//    }
//}
