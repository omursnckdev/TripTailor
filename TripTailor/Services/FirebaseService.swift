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

    // MARK: - Payment Operations

    func savePayment(_ payment: Payment) async throws -> String {
        if let paymentId = payment.id {
            try db.collection("payments").document(paymentId).setData(from: payment, merge: true)
            return paymentId
        } else {
            let docRef = try db.collection("payments").addDocument(from: payment)
            return docRef.documentID
        }
    }

    func getTripPayments(tripId: String) async throws -> [Payment] {
        let snapshot = try await db.collection("payments")
            .whereField("tripId", isEqualTo: tripId)
            .order(by: "date", descending: true)
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: Payment.self) }
    }

    func getUserPayments(userId: String) async throws -> [Payment] {
        let sentPayments = try await db.collection("payments")
            .whereField("fromUserId", isEqualTo: userId)
            .getDocuments()

        let receivedPayments = try await db.collection("payments")
            .whereField("toUserId", isEqualTo: userId)
            .getDocuments()

        let allPayments = sentPayments.documents + receivedPayments.documents
        return allPayments.compactMap { try? $0.data(as: Payment.self) }
    }

    func updatePaymentStatus(paymentId: String, status: Payment.PaymentStatus) async throws {
        try await db.collection("payments").document(paymentId).updateData([
            "status": status.rawValue
        ])
    }

    // MARK: - Photo Operations

    func uploadPhoto(tripId: String, imageData: Data, fileName: String) async throws -> String {
        let storage = Storage.storage()
        let storageRef = storage.reference()
        let photoRef = storageRef.child("trips/\(tripId)/photos/\(fileName)")

        _ = try await photoRef.putDataAsync(imageData)
        let downloadURL = try await photoRef.downloadURL()

        return downloadURL.absoluteString
    }

    func deletePhoto(photoURL: String) async throws {
        let storage = Storage.storage()
        let photoRef = storage.reference(forURL: photoURL)
        try await photoRef.delete()
    }

    func savePhotoMetadata(_ photo: Photo) async throws -> String {
        if let photoId = photo.id {
            try db.collection("photos").document(photoId).setData(from: photo, merge: true)
            return photoId
        } else {
            let docRef = try db.collection("photos").addDocument(from: photo)
            return docRef.documentID
        }
    }

    func getTripPhotos(tripId: String) async throws -> [Photo] {
        let snapshot = try await db.collection("photos")
            .whereField("tripId", isEqualTo: tripId)
            .order(by: "createdAt", descending: true)
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: Photo.self) }
    }

    func deletePhotoMetadata(photoId: String) async throws {
        try await db.collection("photos").document(photoId).delete()
    }

    // MARK: - Booking Operations

    func saveHotelBooking(_ booking: HotelBooking) async throws -> String {
        if let bookingId = booking.id {
            try db.collection("hotelBookings").document(bookingId).setData(from: booking, merge: true)
            return bookingId
        } else {
            let docRef = try db.collection("hotelBookings").addDocument(from: booking)
            return docRef.documentID
        }
    }

    func saveFlightBooking(_ booking: FlightBooking) async throws -> String {
        if let bookingId = booking.id {
            try db.collection("flightBookings").document(bookingId).setData(from: booking, merge: true)
            return bookingId
        } else {
            let docRef = try db.collection("flightBookings").addDocument(from: booking)
            return docRef.documentID
        }
    }

    func getTripHotelBookings(tripId: String) async throws -> [HotelBooking] {
        let snapshot = try await db.collection("hotelBookings")
            .whereField("tripId", isEqualTo: tripId)
            .order(by: "checkInDate", descending: false)
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: HotelBooking.self) }
    }

    func getTripFlightBookings(tripId: String) async throws -> [FlightBooking] {
        let snapshot = try await db.collection("flightBookings")
            .whereField("tripId", isEqualTo: tripId)
            .order(by: "departureTime", descending: false)
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: FlightBooking.self) }
    }

    func deleteHotelBooking(bookingId: String) async throws {
        try await db.collection("hotelBookings").document(bookingId).delete()
    }

    func deleteFlightBooking(bookingId: String) async throws {
        try await db.collection("flightBookings").document(bookingId).delete()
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
