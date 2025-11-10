import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

class FirebaseService {
    static let shared = FirebaseService()
    private let db = Firestore.firestore()
    private let auth = Auth.auth()

    private init() {}

    // MARK: - Authentication

    func signUp(email: String, password: String, displayName: String) async throws -> User {
        let authResult = try await auth.createUser(withEmail: email, password: password)
        let user = User(
            id: authResult.user.uid,
            email: email,
            displayName: displayName,
            profileImageURL: nil,
            interests: [],
            createdAt: Date(),
            isPremium: false
        )
        try await saveUser(user)
        return user
    }

    func signIn(email: String, password: String) async throws -> User {
        let authResult = try await auth.signIn(withEmail: email, password: password)
        return try await getUser(userId: authResult.user.uid)
    }

    func signOut() throws {
        try auth.signOut()
    }

    func resetPassword(email: String) async throws {
        try await auth.sendPasswordReset(withEmail: email)
    }

    // MARK: - User Operations

    func saveUser(_ user: User) async throws {
        guard let userId = user.id else { throw FirebaseError.invalidUserId }
        try db.collection("users").document(userId).setData(from: user)
    }

    func getUser(userId: String) async throws -> User {
        let document = try await db.collection("users").document(userId).getDocument()
        return try document.data(as: User.self)
    }

    func updateUserInterests(userId: String, interests: [String]) async throws {
        try await db.collection("users").document(userId).updateData(["interests": interests])
    }

    // MARK: - Trip Operations

    func saveTrip(_ trip: Trip) async throws -> String {
        if let tripId = trip.id {
            try db.collection("trips").document(tripId).setData(from: trip, merge: true)
            return tripId
        } else {
            let docRef = try db.collection("trips").addDocument(from: trip)
            return docRef.documentID
        }
    }

    func getTrip(tripId: String) async throws -> Trip {
        let document = try await db.collection("trips").document(tripId).getDocument()
        return try document.data(as: Trip.self)
    }

    func getUserTrips(userId: String) async throws -> [Trip] {
        let snapshot = try await db.collection("trips")
            .whereField("participants", arrayContains: userId)
            .order(by: "startDate", descending: true)
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: Trip.self) }
    }

    func deleteTrip(tripId: String) async throws {
        try await db.collection("trips").document(tripId).delete()
    }

    func updateTrip(_ trip: Trip) async throws {
        guard let tripId = trip.id else { throw FirebaseError.invalidTripId }
        var updatedTrip = trip
        updatedTrip.updatedAt = Date()
        try db.collection("trips").document(tripId).setData(from: updatedTrip, merge: true)
    }

    // MARK: - Expense Operations

    func saveExpense(_ expense: Expense) async throws -> String {
        if let expenseId = expense.id {
            try db.collection("expenses").document(expenseId).setData(from: expense, merge: true)
            return expenseId
        } else {
            let docRef = try db.collection("expenses").addDocument(from: expense)
            return docRef.documentID
        }
    }

    func getTripExpenses(tripId: String) async throws -> [Expense] {
        let snapshot = try await db.collection("expenses")
            .whereField("tripId", isEqualTo: tripId)
            .order(by: "date", descending: true)
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: Expense.self) }
    }

    func deleteExpense(expenseId: String) async throws {
        try await db.collection("expenses").document(expenseId).delete()
    }

    // MARK: - Participant Operations

    func addParticipant(tripId: String, userId: String) async throws {
        try await db.collection("trips").document(tripId).updateData([
            "participants": FieldValue.arrayUnion([userId])
        ])
    }

    func removeParticipant(tripId: String, userId: String) async throws {
        try await db.collection("trips").document(tripId).updateData([
            "participants": FieldValue.arrayRemove([userId])
        ])
    }
}

enum FirebaseError: LocalizedError {
    case invalidUserId
    case invalidTripId
    case userNotFound
    case tripNotFound

    var errorDescription: String? {
        switch self {
        case .invalidUserId: return "Invalid user ID"
        case .invalidTripId: return "Invalid trip ID"
        case .userNotFound: return "User not found"
        case .tripNotFound: return "Trip not found"
        }
    }
}
