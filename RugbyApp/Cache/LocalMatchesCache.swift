
import Foundation

final class LocalMatchesCache {

    static let shared = LocalMatchesCache()

    private let fileName = "cached_matches.json"

    private init() {}

    private var fileURL: URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(fileName)
    }

    func save(_ matches: [Match]) throws {

        let data = try JSONEncoder().encode(matches)

        try data.write(
            to: fileURL,
            options: .atomic
        )

        print("Локально сохранено матчей: \(matches.count)")
    }

    // Загружаем матчи с устройства
    func load() throws -> [Match] {

        guard FileManager.default.fileExists(
            atPath: fileURL.path
        ) else {
            return []
        }

        let data = try Data(contentsOf: fileURL)

        let matches = try JSONDecoder().decode(
            [Match].self,
            from: data
        )

        print("Загружено из локального кэша: \(matches.count)")

        return matches
    }
}
