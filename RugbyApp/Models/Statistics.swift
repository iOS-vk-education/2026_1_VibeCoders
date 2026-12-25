import Foundation

struct ScoringEvent: Codable, Identifiable {
    var id: UUID
    let playerSurname: String
    let minute: Int
    
    init(
        id: UUID = UUID(),
        playerSurname: String,
        minute: Int
    ) {
        self.id = id
        self.playerSurname = playerSurname
        self.minute = minute
    }
}

struct TeamStatistics: Codable {
    
    let tries: [ScoringEvent]
    let conversions: [ScoringEvent]
    let yellowCardsCount: Int
    let redCardsCount: Int
    let dropGoalsCount: Int
    let penaltyKicks: [ScoringEvent]
    
}

struct Statistics: Codable {
    let home: TeamStatistics
    let away: TeamStatistics
    
}
