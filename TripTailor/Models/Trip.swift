import Foundation
import FirebaseFirestoreSwift

struct Trip: Codable, Identifiable {
    @DocumentID var id: String?
    var name: String
    var cities: [City]
    var startDate: Date
    var endDate: Date
    var budget: Double?
    var currency: String
    var interests: [String]
    var days: [DayPlan]
    var participants: [String] // User IDs
    var createdBy: String // User ID
    var createdAt: Date
    var updatedAt: Date
    var isMultiCity: Bool

    var numberOfDays: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0 + 1
    }

    var totalEstimatedCost: Double {
        days.flatMap { $0.places }.reduce(0) { $0 + ($1.estimatedCost ?? 0) }
    }
}

struct City: Codable, Identifiable {
    var id: String { name }
    var name: String
    var country: String
    var latitude: Double
    var longitude: Double
    var arrivalDate: Date?
    var departureDate: Date?
}

struct DayPlan: Codable, Identifiable {
    var id: String = UUID().uuidString
    var date: Date
    var dayNumber: Int
    var places: [Place]
    var notes: String?
    var estimatedTotalCost: Double {
        places.reduce(0) { $0 + ($1.estimatedCost ?? 0) }
    }
}

struct Place: Codable, Identifiable {
    var id: String = UUID().uuidString
    var placeId: String? // Google Place ID
    var name: String
    var address: String?
    var latitude: Double
    var longitude: Double
    var category: PlaceCategory
    var visitTime: Date?
    var duration: Int? // minutes
    var estimatedCost: Double?
    var rating: Double?
    var photoReference: String?
    var description: String?
    var isCustom: Bool
    var order: Int
}

enum PlaceCategory: String, Codable, CaseIterable {
    case restaurant = "Restaurant"
    case cafe = "Cafe"
    case museum = "Museum"
    case attraction = "Attraction"
    case park = "Park"
    case shopping = "Shopping"
    case nightlife = "Nightlife"
    case photoSpot = "Photo Spot"
    case accommodation = "Accommodation"
    case transportation = "Transportation"
    case custom = "Custom"

    var icon: String {
        switch self {
        case .restaurant: return "fork.knife"
        case .cafe: return "cup.and.saucer.fill"
        case .museum: return "building.columns.fill"
        case .attraction: return "star.fill"
        case .park: return "tree.fill"
        case .shopping: return "bag.fill"
        case .nightlife: return "moon.stars.fill"
        case .photoSpot: return "camera.fill"
        case .accommodation: return "bed.double.fill"
        case .transportation: return "car.fill"
        case .custom: return "pin.fill"
        }
    }
}
