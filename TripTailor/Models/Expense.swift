import Foundation
import FirebaseFirestoreSwift

struct Expense: Codable, Identifiable {
    @DocumentID var id: String?
    var tripId: String
    var amount: Double
    var currency: String
    var description: String
    var category: ExpenseCategory
    var paidBy: String // User ID
    var splitBetween: [String] // User IDs
    var date: Date
    var placeId: String? // Reference to Place if applicable
    var createdAt: Date

    var amountPerPerson: Double {
        guard !splitBetween.isEmpty else { return amount }
        return amount / Double(splitBetween.count)
    }
}

enum ExpenseCategory: String, Codable, CaseIterable {
    case food = "Food"
    case transportation = "Transportation"
    case accommodation = "Accommodation"
    case activities = "Activities"
    case shopping = "Shopping"
    case other = "Other"

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .transportation: return "car.fill"
        case .accommodation: return "bed.double.fill"
        case .activities: return "ticket.fill"
        case .shopping: return "bag.fill"
        case .other: return "dollarsign.circle.fill"
        }
    }
}

struct Debt: Codable, Identifiable {
    var id: String { "\(debtor)-\(creditor)" }
    var debtor: String // User ID who owes money
    var creditor: String // User ID who is owed money
    var amount: Double
    var currency: String
    var tripId: String
    var isSettled: Bool
    var settledAt: Date?
}
