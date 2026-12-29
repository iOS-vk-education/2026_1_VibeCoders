
import Foundation

import SwiftSoup


struct RugbyMatch: Identifiable, Codable, Sendable {
    
    struct Score: Codable, Equatable, Sendable {
        let first: Int
        let second: Int
    }
    
    let id: String
    let firstTeam: String
    let secondTeam: String
    let firstLogo: URL
    let secondLogo: URL
    let tournament: String
    let round: String?
    let dateText: String
    let score: Score?
}


enum RugbyLoadError: LocalizedError {
    case invalidResponse
    case httpStatus(Int)
    case invalidEncoding
    case changedMarkup
    
    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "The server did not return an HTTP response."
        case .httpStatus(let code): return "The server returned HTTP \(code)."
        case .invalidEncoding: return "The response is not UTF-8 HTML."
        case .changedMarkup: return "The match list is missing or its markup has changed."
        }
    }
}


private struct MatchesAJAXResponse: Decodable {
    let success: Bool
    let data: MatchesAJAXData
}

private struct MatchesAJAXData: Decodable {
    let message: String?
    let content: String?
}


enum RugbyMatches {
    static func loadDateForTesting() async throws -> [RugbyMatch] {
        return try await loadDate("2026-11-08")
    }
    
    static let source = URL(
        string: "https://rugby.ru/wp-admin/admin-ajax.php"
    )!
    private static let pageURL = URL(
        string: "https://rugby.ru/matches/"
    )!
    
    static func loadAll(year: Int) async throws -> [RugbyMatch] {
        let calendar = Calendar(identifier: .gregorian)
        var utcCalendar = calendar
        utcCalendar.timeZone = TimeZone(secondsFromGMT: 0)!
        guard let startDate = utcCalendar.date(
            from: DateComponents(year: year, month: 1, day: 1)
        ),
              let nextYear = utcCalendar.date(
                from: DateComponents(year: year + 1, month: 1, day: 1)
              ) else {
            throw RugbyLoadError.invalidEncoding
        }
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        let dayCount = utcCalendar.dateComponents(
            [.day],
            from: startDate,
            to: nextYear
        ).day!
        
        var allMatches: [RugbyMatch] = []
        var ids = Set<String>()
        for offset in 0..<dayCount {
            
            try Task.checkCancellation()
            
            guard let date = utcCalendar.date(
                byAdding: .day,
                value: offset,
                to: startDate
            ) else {
                continue
            }
            
            let dateString = formatter.string(from: date)
            
            print("Загружаем матчи за: \(dateString)")
            
            let dailyMatches = try await loadDate(dateString)
            
            for match in dailyMatches {
                
                guard RugbyTournamentFilter.contains(
                    match.tournament
                ) else {
                    continue
                }
                
                if ids.insert(match.id).inserted {
                    allMatches.append(match)
                }
            }
            
            if offset < dayCount - 1 {
                try await Task.sleep(
                    nanoseconds: 250_000_000
                )
            }
        }
        
        print("Всего найдено матчей нужных турниров: \(allMatches.count)")
        
        return allMatches
        
    }
    
    static func loadLast(days: Int = 7, from date: Date = Date()) async throws -> [RugbyMatch] {
        let calendar = Calendar.current
        
        guard days > 0 else {
            return []
        }
        
        let today = calendar.startOfDay(for: date)
        
        guard let startDate = calendar.date(
            byAdding: .day,
            value: -(days - 1),
            to: today
        ) else {
            throw RugbyLoadError.invalidEncoding
        }
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        
        var allMatches: [RugbyMatch] = []
        var ids = Set<String>()
        
        for offset in 0..<days {
            try Task.checkCancellation()
            
            guard let currentDate = calendar.date(
                byAdding: .day,
                value: offset,
                to: startDate
            ) else {
                continue
            }
            
            let dateString = formatter.string(from: currentDate)
            
            print("Загружаем матчи за: \(dateString)")
            
            let dailyMatches = try await loadDate(dateString)
            
            for match in dailyMatches {
                guard RugbyTournamentFilter.contains(match.tournament) else {
                    continue
                }
                
                if ids.insert(match.id).inserted {
                    allMatches.append(match)
                }
            }
            
            if offset < days - 1 {
                try await Task.sleep(nanoseconds: 250_000_000)
            }
        }
        
        print("Всего найдено матчей за последние \(days) дней: \(allMatches.count)")
        
        return allMatches
    }

    private static func loadDate(_ date: String) async throws -> [RugbyMatch] {
        
        var request = URLRequest(url: source)
        request.httpMethod = "POST"
        request.timeoutInterval = 30
        
        request.setValue(
            "application/x-www-form-urlencoded; charset=UTF-8",
            forHTTPHeaderField: "Content-Type"
        )
        
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )
        
        request.setValue(
            pageURL.absoluteString,
            forHTTPHeaderField: "Referer"
        )
        
        request.setValue(
            "XMLHttpRequest",
            forHTTPHeaderField: "X-Requested-With"
        )
        
        let body = """
            filter%5Btournament%5D=none&filter%5Bdate%5D=\(date)&filter%5Bweek%5D=&action=matches_filter
            """
        
        request.httpBody = Data(body.utf8)
        
        let (data, response) = try await URLSession.shared.data(
            for: request
        )
        
        guard let response = response as? HTTPURLResponse else {
            throw RugbyLoadError.invalidResponse
        }
        
        print("\n========== AJAX DEBUG ==========")
        print("Дата: \(date)")
        print("HTTP: \(response.statusCode)")
        
        guard (200..<300).contains(response.statusCode) else {
            print("HTTP ERROR")
            print(String(data: data, encoding: .utf8) ?? "Не UTF-8")
            throw RugbyLoadError.httpStatus(response.statusCode)
        }
        
        guard let responseText = String(
            data: data,
            encoding: .utf8
        ) else {
            throw RugbyLoadError.invalidEncoding
        }
        
        print("Ответ сервера:")
        print(responseText)
        
        let result: MatchesAJAXResponse
        
        do {
            result = try JSONDecoder().decode(
                MatchesAJAXResponse.self,
                from: data
            )
        } catch {
            print("ОШИБКА JSON:")
            print(error)
            throw error
        }
        
        print("SUCCESS: \(result.success)")
        print("MESSAGE: \(result.data.message ?? "nil")")
        
        guard result.success else {
            if result.data.message == "nothing" {
                print("Матчей нет")
                return []
            }
            
            print("Сервер вернул ошибку: \(result.data.message ?? "неизвестно")")
            throw RugbyLoadError.changedMarkup
        }
        
        guard let html = result.data.content else {
            print("CONTENT ОТСУТСТВУЕТ")
            return []
        }
        
        print("HTML размер: \(html.utf8.count) байт")
        
        do {
            let matches = try parse(html)
            print("Найдено карточек: \(matches.count)")
            print("========== END DEBUG ==========\n")
            return matches
        } catch {
            print("ОШИБКА РАЗБОРА HTML: \(error)")
            print("HTML, полученный от сервера:")
            print(html)
            throw error
        }
    }

    static func parse(_ html: String) throws -> [RugbyMatch] {
        let document = try SwiftSoup.parse(html, pageURL.absoluteString)
        
        let cards = try document.select(".match_preview")
        var matches: [RugbyMatch] = []
        
        for card in cards {
            do {
                let details = try card.select(".match_preview--params > li")
                
                guard details.size() >= 1 else {
                    print("Пропущена карточка: не найден турнир")
                    continue
                }
                
                let tournament = try details[0].text()
                
                guard RugbyTournamentFilter.contains(tournament) else {
                    print("Пропускаем ненужный турнир: \(tournament)")
                    continue
                }
                

                guard let link = try card.select("a.match_preview-link[href]").first() else {
                    print("Пропущен матч: нет ссылки")
                    continue
                }
                
                guard let date = try card.select(".match_preview-tournament span").first() else {
                    print("Пропущен матч: нет даты")
                    continue
                }
                
                guard let firstRow =  try card.select(".match-row").first() else {
                    print("Пропущен матч: нет строки команды")
                    continue
                }
                
                let teams = try firstRow.select(".match-team")
                
                guard teams.size() == 2 else {
                    print("Пропущен матч: найдено не две команды")
                    continue
                }
                
                let id = try link.absUrl("href")
                let firstTeam = try teams[0].select("span").text()
                let secondTeam = try teams[1].select("span").text()
                
                let roundText = details.size() >= 2
                    ? try details[1].text()
                    : ""

                let round: String? = {
                    let value = roundText.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )

                    guard !value.isEmpty, value != "-" else {
                        return nil
                    }

                    return value
                }()
                
                let dateText = try date.text()
                
                guard !id.isEmpty,
                      !firstTeam.isEmpty,
                      !secondTeam.isEmpty,
                      !dateText.isEmpty,
                      let firstLogo = try logo(in: teams[0]),
                      let secondLogo = try logo(in: teams[1]) else {
                    
                    print("Пропущен матч: не хватает обязательных данных")
                    continue
                }
                
                let parts = try card.select (".match-time > time > span")
                var score: RugbyMatch.Score?
                
                if parts.size() == 3,
                   try parts[1].text() == "-",
                   let first = Int(try parts[0].text()),
                   let second = Int(try parts[2].text()),
                   first >= 0,
                   second >= 0 {
                    
                    score = RugbyMatch.Score(
                        first: first,
                        second: second
                    )
                }
                
                let match = RugbyMatch(
                    id: id,
                    firstTeam: firstTeam,
                    secondTeam: secondTeam,
                    firstLogo: firstLogo,
                    secondLogo: secondLogo,
                    tournament: tournament,
                    round: round,
                    dateText: dateText,
                    score: score
                )
                
                matches.append(match)
                
                print("НАЙДЕН МАТЧ: \(firstTeam) — \(secondTeam)")
            }
            catch {
                print("ОШИБКА ОДНОЙ КАРТОЧКИ: \(error.localizedDescription)")
                continue
                
            }
        }
        return matches
    }

    private static func logo(in team: Element) throws -> URL? {
        guard let image = try team.select("img[src]").first() else { return nil }
        return URL(string: try image.absUrl("src"))
    }
}
