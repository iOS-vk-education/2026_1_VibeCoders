import Foundation

struct TournamentSource {
    let name: String
    let url: URL
    let tableName: String

    static let all: [TournamentSource] = [
        TournamentSource(
            name: "Чемпионат России 2026",
            url: URL(string: "https://rugby.ru/seasons/chempionat-rossii-2026/")!,
            tableName: "Регулярный чемпионат"
        ),
        TournamentSource(
            name: "Лига молодёжных команд 2026",
            url: URL(string: "https://rugby.ru/seasons/liga-molodjozhnyh-komand-2026/")!,
            tableName: "Итоговая таблица"
        ),
        TournamentSource(
            name: "Высшая лига 2026",
            url: URL(string: "https://rugby.ru/seasons/vysshaya-liga-2026/")!,
            tableName: "Итоговая таблица"
        )
    ]
}
