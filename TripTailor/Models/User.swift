import Foundation
import FirebaseFirestoreSwift

struct User: Codable, Identifiable {
    @DocumentID var id: String?
    var email: String
    var displayName: String
    var profileImageURL: String?
    var interests: [String]
    var createdAt: Date
    var isPremium: Bool
    var preferredLanguage: String?

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case displayName
        case profileImageURL
        case interests
        case createdAt
        case isPremium
        case preferredLanguage
    }
}
