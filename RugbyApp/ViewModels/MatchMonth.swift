import Foundation

struct MatchMonth: Identifiable, Hashable {
    let year: Int
    let month: Int
    
    var id: String {
        "\(year)-\(month)"
    }
    
    var title: String {
        var components = DateComponents()
        components.year = year
        components.month = month
        
        let date = Calendar.current.date(from: components) ?? .now
        
        return date.formatted(
            .dateTime
                .month(.wide)
                .year()
                .locale(Locale(identifier: "ru_RU"))
        )
    }
}

struct MatchDayGroup: Identifiable {
    let date: Date
    let matches: [Match]

    var id: Date {
        date
    }
}

struct MatchMonthGroup: Identifiable {
    let month: MatchMonth
    let days: [MatchDayGroup]

    var id: MatchMonth {
        month
    }
}
