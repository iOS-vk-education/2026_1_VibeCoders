import Foundation
import FirebaseFirestore

final class FirebaseService {
    static let shared = FirebaseService()
    private let db = Firestore.firestore()
    private let matchesCollection = "matches"
    private let tournamentsCollection = "tournaments"
    private init() {}
    
    func saveMatch (match: Match) async throws {
        let data = try Firestore.Encoder().encode(match)
        try await db
            .collection(matchesCollection)
            .document(match.id)
            .setData(data)
        
    }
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
    
}
