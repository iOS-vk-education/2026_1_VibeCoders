import Foundation

enum RugbyTournamentFilter {
    static let allowedTournaments: Set<String> = [
        "Чемпионат России по регби-7 2026",
            "Чемпионат России 2026",
            "Высшая лига 2026",
            "Высшая лига по регби-7 2026",
        "Лига молодёжных команд 2026"
    ]
    
    
    static func contains(_ tournament: String) -> Bool {
        let normalizedTournament = normalize(tournament)

        return allowedTournaments.contains { allowed in
            normalizedTournament.contains(normalize(allowed))
        }
    }

    
    static func normalize(_ value: String) -> String {
        value
            .lowercased()
            .replacingOccurrences(
                of: "[^a-zа-яё0-9]",
                with: "",
                options: .regularExpression
            )
    }
}

