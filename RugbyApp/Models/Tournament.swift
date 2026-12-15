import Foundation

struct Tournament: Identifiable, Codable {
    let id: String
    let name: String
    let sourceURL: String
    let tables: [TournamentTable]
}

struct TournamentTable: Codable {
    let name: String
    let rows: [TournamentTeamData]
}

struct TournamentTeamData: Codable {
    let place: Int
    let teamName: String
    let games: Int
    let wins: Int
    let draws: Int
    let losses: Int
    let pointsFor: Int
    let pointsAgainst: Int
    let bonusPoints: Int
    let tablePoints: Int

    var pointsDifference: Int {
        pointsFor - pointsAgainst
    }
}
