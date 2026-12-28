import Foundation
import FirebaseFirestore

final class FirebaseService {
    static let shared = FirebaseService()
    private let db = Firestore.firestore()
    private let matchesCollection = "matches"
    private let tournamentsCollection = "tournaments"
    private init() {}
    
    func saveMatches (matches: [Match]) async throws {
        let encoder = Firestore.Encoder()
        
        for startIndex in stride(from: 0, to: matches.count, by: 500) {
            let batch = db.batch()
            let endIndex = min(startIndex+500, matches.count)
            for match in matches[startIndex..<endIndex] {
                let data = try encoder.encode(match)
                let document = db.collection(matchesCollection).document(match.id)
                batch.setData(data, forDocument: document, merge: true)
            }
            try await batch.commit()
        }
    }
    func fetchMatches() async throws -> [Match] {
        let snapshot = try await db.collection(matchesCollection).order(by: "date").getDocuments()
        let matches = try snapshot.documents.map {
            document in try document.data(as: Match.self)
        }
        let filteredMatches = matches.filter { match in
            RugbyTournamentFilter.contains(match.tournament)
        }
        return filteredMatches
    }

    func saveTournaments(_ tournaments: [Tournament]) async throws {
        let encoder = Firestore.Encoder()

        for tournament in tournaments {
            let data = try encoder.encode(tournament)
            let document = db.collection(tournamentsCollection).document(tournament.id)
            try await document.setData(data)
        }
    }

    func fetchTournaments() async throws -> [Tournament] {
        let snapshot = try await db.collection(tournamentsCollection)
            .order(by: "name")
            .getDocuments()

        return try snapshot.documents.map { document in
            try document.data(as: Tournament.self)
        }
    }
}
