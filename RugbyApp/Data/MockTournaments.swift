import Foundation

enum MockTournaments {
    static let items: [Tournament] = [
        Tournament(
            id: "chempionat-rossii-2026",
            name: "Чемпионат России 2026",
            sourceURL: "https://rugby.ru/seasons/chempionat-rossii-2026/",
            tables: [
                TournamentTable(
                    name: "Регулярный чемпионат",
                    rows: [
                        TournamentTeamData(
                            place: 1, teamName: "Динамо",
                            games: 12, wins: 11, draws: 0, losses: 1,
                            pointsFor: 471, pointsAgainst: 183,
                            bonusPoints: 6, tablePoints: 50
                        ),
                        TournamentTeamData(
                            place: 2, teamName: "Енисей-СТМ",
                            games: 12, wins: 9, draws: 1, losses: 2,
                            pointsFor: 464, pointsAgainst: 227,
                            bonusPoints: 9, tablePoints: 47
                        )
                    ]
                ),
                TournamentTable(
                    name: "Турнир за 5–7 место",
                    rows: [
                        TournamentTeamData(
                            place: 1, teamName: "Локомотив",
                            games: 2, wins: 2, draws: 0, losses: 0,
                            pointsFor: 67, pointsAgainst: 49,
                            bonusPoints: 1, tablePoints: 9
                        ),
                        TournamentTeamData(
                            place: 2, teamName: "Слава МАР",
                            games: 2, wins: 1, draws: 0, losses: 1,
                            pointsFor: 42, pointsAgainst: 43,
                            bonusPoints: 0, tablePoints: 4
                        )
                    ]
                )
            ]
        ),
        Tournament(
            id: "mock-kubok-rossii-2026",
            name: "Кубок России 2026",
            sourceURL: "https://example.com/mock-kubok-rossii-2026/",
            tables: [
                TournamentTable(
                    name: "Группа А",
                    rows: [
                        TournamentTeamData(
                            place: 1, teamName: "Стрела-Ак Барс",
                            games: 3, wins: 3, draws: 0, losses: 0,
                            pointsFor: 95, pointsAgainst: 42,
                            bonusPoints: 2, tablePoints: 14
                        ),
                        TournamentTeamData(
                            place: 2, teamName: "Красный Яр",
                            games: 3, wins: 2, draws: 0, losses: 1,
                            pointsFor: 76, pointsAgainst: 58,
                            bonusPoints: 1, tablePoints: 9
                        )
                    ]
                )
            ]
        )
    ]
}
