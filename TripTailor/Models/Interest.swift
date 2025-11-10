import Foundation

enum Interest: String, CaseIterable, Codable {
    case history = "History"
    case art = "Art"
    case food = "Food"
    case nature = "Nature"
    case adventure = "Adventure"
    case photography = "Photography"
    case nightlife = "Nightlife"
    case shopping = "Shopping"
    case architecture = "Architecture"
    case culture = "Culture"
    case beaches = "Beaches"
    case museums = "Museums"
    case localExperiences = "Local Experiences"
    case familyFriendly = "Family Friendly"
    case budget = "Budget"
    case luxury = "Luxury"

    var icon: String {
        switch self {
        case .history: return "book.fill"
        case .art: return "paintpalette.fill"
        case .food: return "fork.knife"
        case .nature: return "leaf.fill"
        case .adventure: return "figure.hiking"
        case .photography: return "camera.fill"
        case .nightlife: return "moon.stars.fill"
        case .shopping: return "bag.fill"
        case .architecture: return "building.columns.fill"
        case .culture: return "theatermasks.fill"
        case .beaches: return "beach.umbrella.fill"
        case .museums: return "building.2.fill"
        case .localExperiences: return "person.2.fill"
        case .familyFriendly: return "figure.and.child.holdinghands"
        case .budget: return "dollarsign.circle"
        case .luxury: return "sparkles"
        }
    }
}
