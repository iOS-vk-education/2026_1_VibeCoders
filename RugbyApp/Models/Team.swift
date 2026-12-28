
import Foundation

struct Team: Identifiable, Codable {
    let id: String
    let name: String
    let photo: String
    
    init(id: String, name: String, photo: String) {
        self.id = id
        self.name = name
        self.photo = photo
    }
    
}
