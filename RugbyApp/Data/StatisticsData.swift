
import Foundation

enum StatisticsData {
    
    static let demoStatistics = Statistics(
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
            yellowCardsCount: 1,
            redCardsCount: 0,
            dropGoalsCount: 0,
            penaltyKicks: [
                ScoringEvent(playerSurname: "Козлов", minute: 20),
                ScoringEvent(playerSurname: "Козлов", minute: 60)
            ]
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
            yellowCardsCount: 2,
            redCardsCount: 0,
            dropGoalsCount: 1,
            penaltyKicks: [
                ScoringEvent(playerSurname: "Морозов", minute: 50)
            ]
        )
    )
}
