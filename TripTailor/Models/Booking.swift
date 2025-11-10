//
//  Booking.swift
//  TripTailor
//
//  Created by Claude on 2025-11-10.
//

import Foundation
import FirebaseFirestoreSwift

// MARK: - Hotel Booking
struct HotelBooking: Codable, Identifiable {
    @DocumentID var id: String?
    var tripId: String
    var hotelName: String
    var hotelAddress: String
    var hotelId: String? // External booking service ID
    var checkInDate: Date
    var checkOutDate: Date
    var numberOfNights: Int
    var numberOfGuests: Int
    var numberOfRooms: Int
    var roomType: String?
    var pricePerNight: Double
    var totalPrice: Double
    var currency: String
    var bookingReference: String?
    var confirmationNumber: String?
    var bookingStatus: BookingStatus
    var bookedBy: String // User ID
    var bookedAt: Date
    var cancellationPolicy: String?
    var amenities: [String]
    var location: BookingLocation?
    var images: [String] // URLs
    var rating: Double?
    var phoneNumber: String?
    var email: String?
    var checkInTime: String?
    var checkOutTime: String?
    var specialRequests: String?

    enum CodingKeys: String, CodingKey {
        case id, tripId, hotelName, hotelAddress, hotelId
        case checkInDate, checkOutDate, numberOfNights, numberOfGuests, numberOfRooms
        case roomType, pricePerNight, totalPrice, currency
        case bookingReference, confirmationNumber, bookingStatus
        case bookedBy, bookedAt, cancellationPolicy, amenities
        case location, images, rating, phoneNumber, email
        case checkInTime, checkOutTime, specialRequests
    }
}

// MARK: - Flight Booking
struct FlightBooking: Codable, Identifiable {
    @DocumentID var id: String?
    var tripId: String
    var flightNumber: String
    var airline: String
    var airlineCode: String?
    var departureAirport: Airport
    var arrivalAirport: Airport
    var departureTime: Date
    var arrivalTime: Date
    var duration: Int // Minutes
    var stops: Int
    var stopLocations: [String]?
    var cabin: CabinClass
    var seatNumber: String?
    var passengers: [Passenger]
    var price: Double
    var currency: String
    var bookingReference: String?
    var confirmationNumber: String?
    var pnr: String? // Passenger Name Record
    var bookingStatus: BookingStatus
    var bookedBy: String // User ID
    var bookedAt: Date
    var baggageAllowance: BaggageInfo?
    var cancellationPolicy: String?
    var isRoundTrip: Bool
    var returnFlightId: String? // If round trip

    enum CodingKeys: String, CodingKey {
        case id, tripId, flightNumber, airline, airlineCode
        case departureAirport, arrivalAirport, departureTime, arrivalTime
        case duration, stops, stopLocations, cabin, seatNumber
        case passengers, price, currency
        case bookingReference, confirmationNumber, pnr, bookingStatus
        case bookedBy, bookedAt, baggageAllowance, cancellationPolicy
        case isRoundTrip, returnFlightId
    }
}

// MARK: - Supporting Types
enum BookingStatus: String, Codable {
    case pending = "pending"
    case confirmed = "confirmed"
    case cancelled = "cancelled"
    case completed = "completed"
}

enum CabinClass: String, Codable {
    case economy = "economy"
    case premiumEconomy = "premium_economy"
    case business = "business"
    case first = "first"

    var displayName: String {
        switch self {
        case .economy: return "Economy"
        case .premiumEconomy: return "Premium Economy"
        case .business: return "Business"
        case .first: return "First Class"
        }
    }
}

struct Airport: Codable {
    var code: String // IATA code (e.g., "JFK")
    var name: String
    var city: String
    var country: String
    var terminal: String?
}

struct Passenger: Codable, Identifiable {
    var id: String
    var firstName: String
    var lastName: String
    var dateOfBirth: Date?
    var passportNumber: String?
    var nationality: String?
    var userId: String? // Link to trip participant
}

struct BaggageInfo: Codable {
    var carryOnAllowed: Int
    var carryOnWeight: Double?
    var checkedAllowed: Int
    var checkedWeight: Double?
    var weightUnit: String // "kg" or "lbs"
}

struct BookingLocation: Codable {
    var latitude: Double
    var longitude: Double
    var address: String
}
