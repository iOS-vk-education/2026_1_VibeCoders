
import Foundation

struct Match: Identifiable, Codable {
    let id: String
    var homeTeam: Team
    var awayTeam: Team
    var homeScore: Int?
    var awayScore: Int?
    var date: Date
    var tournament: String
    var round: String?
    var statistics: Statistics? = nil
    
    init (id: String, homeTeam: Team, awayTeam: Team, homeScore: Int? = nil,
    awayScore: Int? = nil, date: Date = .now, tournament: String, round: String? = nil, statistics: Statistics? = nil) {
        self.id = id
        self.homeTeam = homeTeam
        self.awayTeam = awayTeam
        self.homeScore = homeScore
        self.awayScore = awayScore
        self.date = date
        self.tournament = tournament
        self.round = round
        self.statistics = statistics
    }
}
