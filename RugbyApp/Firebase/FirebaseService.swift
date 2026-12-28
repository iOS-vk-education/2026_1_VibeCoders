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
    
    func saveMatchStatistics(
        statistics: Statistics,
        matchId: String
    ) async throws {

        let data = try Firestore.Encoder().encode(statistics)

        try await db.collection("matchStatistics")
            .document(matchId)
            .setData(data, merge: true)
    }
    
    func fetchMatchStatistics(
        matchId: String
    ) async throws -> Statistics? {

        let document = try await db.collection("matchStatistics")
            .document(matchId)
            .getDocument()

        guard document.exists else {
            return nil
        }

        return try document.data(as: Statistics.self)
    }
    
}
