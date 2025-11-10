//
//  Payment.swift
//  TripTailor
//
//  Created by Claude on 2025-11-10.
//

import Foundation
import FirebaseFirestoreSwift

struct Payment: Codable, Identifiable {
    @DocumentID var id: String?
    var tripId: String
    var fromUserId: String // Person paying
    var toUserId: String // Person receiving
    var amount: Double
    var currency: String
    var paymentMethod: PaymentMethod
    var status: PaymentStatus
    var date: Date
    var transactionId: String?
    var debtIds: [String] // Related debt IDs being settled
    var createdAt: Date

    enum PaymentMethod: String, Codable {
        case applePay = "apple_pay"
        case manual = "manual"
        case other = "other"
    }

    enum PaymentStatus: String, Codable {
        case pending = "pending"
        case processing = "processing"
        case completed = "completed"
        case failed = "failed"
        case cancelled = "cancelled"
    }

    enum CodingKeys: String, CodingKey {
        case id
        case tripId
        case fromUserId
        case toUserId
        case amount
        case currency
        case paymentMethod
        case status
        case date
        case transactionId
        case debtIds
        case createdAt
    }
}
