import Foundation

struct ScoringEvent: Codable, Identifiable {
    var id: String {
        "\(playerSurname)-\(minute)"
    }
    let playerSurname: String
    let minute: Int
}

struct TeamStatistics: Codable {
    
    let tries: [ScoringEvent]
    let conversions: [ScoringEvent]
    let yellowCard: Int
    let redCard: Int
    let dropGoals: Int
    let penaltyKick: [ScoringEvent]
    let fifty22: Int
    
   
}

struct Statistics: Codable {
    let home: TeamStatistics
    let away: TeamStatistics
    
}
