import Foundation
import Combine

@MainActor
final class MatchFilterViewModel: ObservableObject{
    @Published var selectedTeam: String?
    @Published var selectedTournament: String?
    @Published var selectedMonth: MatchMonth?
    
    @Published private var matches: [Match]
    
    init(matches: [Match]) {
        self.matches = matches
    }
    
    func updateMatches(_ matches: [Match]) {
        self.matches = matches

        if let selectedTeam,
           !availableTeams.contains(selectedTeam) {
            self.selectedTeam = nil
        }

        if let selectedTournament,
           !availableTournaments.contains(selectedTournament) {
            self.selectedTournament = nil
        }

        if let selectedMonth,
           !availableMonths.contains(selectedMonth) {
            self.selectedMonth = nil
        }
    }
    
    var availableTeams: [String] {
        let teams = matches.flatMap {
            [$0.homeTeam.name, $0.awayTeam.name]
        }
        
        return Array(Set(teams)).sorted()
    }
    
    var availableTournaments: [String] {
        return Array(Set(matches.map{ $0.tournament })).sorted()
    }
    
    var availableMonths: [MatchMonth] {
        let calendar = Calendar.current
        
        let months = matches.map { match in
            let components = calendar.dateComponents(
                [.year, .month],
                from: match.date
            )
            return MatchMonth(
                year: components.year ?? 0,
                month: components.month ?? 0
            )
        }
        
        return Array(Set(months)).sorted() {
            if $0.year != $1.year {
                return $0.year>$1.year
            }
            
            return $0.month > $1.month
        }
    }
    var filteredAndSortedMatches: [Match] {
        matches.filter { match in

            if let selectedTeam {
                let homeTeam = match.homeTeam.name
                    .trimmingCharacters(in: .whitespacesAndNewlines)

                let awayTeam = match.awayTeam.name
                    .trimmingCharacters(in: .whitespacesAndNewlines)

                guard homeTeam == selectedTeam ||
                      awayTeam == selectedTeam else {
                    return false
                }
            }

            if let selectedTournament {
                let tournament = match.tournament
                    .trimmingCharacters(in: .whitespacesAndNewlines)

                guard tournament == selectedTournament else {
                    return false
                }
            }

            if let selectedMonth {
                let components = Calendar.current.dateComponents(
                    [.year, .month],
                    from: match.date
                )

                guard components.year == selectedMonth.year &&
                      components.month == selectedMonth.month else {
                    return false
                }
            }

            return true
        }
        .sorted {
            $0.date > $1.date
        }
    }
    
    var groupedMatches: [MatchMonthGroup] {
        let calendar = Calendar.current
        
        var groupedByMonth = Dictionary(
            grouping: filteredAndSortedMatches
        ) {
            match in
            let components = calendar.dateComponents(
                [.year, .month],
                from: match.date
            )
            return MatchMonth(
                year: components.year ?? 0,
                month: components.month ?? 0
            )
        }
        return groupedByMonth.map { month, monthMatches in
            let groupedByDay = Dictionary(
                grouping: monthMatches
            ) { match in
                calendar.startOfDay(for: match.date)
            }
            let days = groupedByDay.map {
                date, dayMatches in
                MatchDayGroup(
                    date: date,
                    matches: dayMatches.sorted {
                        $0.date > $1.date
                    }
                )
            }
                .sorted {
                    $0.date > $1.date
                }
            return MatchMonthGroup(
                month: month,
                days: days
            )
        }
        .sorted {
            if $0.month.year != $1.month.year {
                return $0.month.year > $1.month.year
            }
            
            return $0.month.month > $1.month.month
        }
    }
    var hasActiveFilters: Bool {
        selectedTeam != nil ||
        selectedTournament != nil ||
        selectedMonth != nil
    }
    
    func resetFilters() {
        selectedTeam = nil
        selectedTournament = nil
        selectedMonth = nil
    }
}
