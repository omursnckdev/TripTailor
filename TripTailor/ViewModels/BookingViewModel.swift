//
//  BookingViewModel.swift
//  TripTailor
//
//  Created by Claude on 2025-11-10.
//

import Foundation
import FirebaseAuth

@MainActor
class BookingViewModel: ObservableObject {
    @Published var hotelBookings: [HotelBooking] = []
    @Published var flightBookings: [FlightBooking] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let firebaseService = FirebaseService.shared
    private let bookingService = BookingService.shared

    // MARK: - Load Bookings

    func loadBookings(for tripId: String) async {
        isLoading = true
        errorMessage = nil

        async let hotels = firebaseService.getTripHotelBookings(tripId: tripId)
        async let flights = firebaseService.getTripFlightBookings(tripId: tripId)

        do {
            hotelBookings = try await hotels
            flightBookings = try await flights
        } catch {
            errorMessage = "error_loading_trip".localized
            print("Error loading bookings: \(error)")
        }

        isLoading = false
    }

    // MARK: - Hotel Booking

    func searchHotels(
        city: String,
        checkIn: Date,
        checkOut: Date,
        guests: Int,
        rooms: Int
    ) async -> [HotelSearchResult] {
        isLoading = true
        errorMessage = nil

        do {
            let results = try await bookingService.searchHotels(
                city: city,
                checkIn: checkIn,
                checkOut: checkOut,
                guests: guests,
                rooms: rooms
            )
            isLoading = false
            return results
        } catch {
            errorMessage = "error_generic".localized
            isLoading = false
            return []
        }
    }

    func createHotelBooking(
        tripId: String,
        hotel: HotelSearchResult,
        checkIn: Date,
        checkOut: Date,
        guests: Int,
        rooms: Int
    ) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        isLoading = true
        errorMessage = nil

        do {
            let booking = try await bookingService.createHotelBooking(
                tripId: tripId,
                hotel: hotel,
                checkIn: checkIn,
                checkOut: checkOut,
                guests: guests,
                rooms: rooms,
                userId: userId
            )

            hotelBookings.append(booking)
        } catch {
            errorMessage = "error_generic".localized
            print("Error creating hotel booking: \(error)")
        }

        isLoading = false
    }

    // MARK: - Flight Booking

    func searchFlights(
        from: String,
        to: String,
        departureDate: Date,
        returnDate: Date?,
        passengers: Int,
        cabin: CabinClass
    ) async -> [FlightSearchResult] {
        isLoading = true
        errorMessage = nil

        do {
            let results = try await bookingService.searchFlights(
                from: from,
                to: to,
                departureDate: departureDate,
                returnDate: returnDate,
                passengers: passengers,
                cabin: cabin
            )
            isLoading = false
            return results
        } catch {
            errorMessage = "error_generic".localized
            isLoading = false
            return []
        }
    }

    func createFlightBooking(
        tripId: String,
        flight: FlightSearchResult,
        passengers: [Passenger]
    ) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        isLoading = true
        errorMessage = nil

        do {
            let booking = try await bookingService.createFlightBooking(
                tripId: tripId,
                flight: flight,
                passengers: passengers,
                userId: userId
            )

            flightBookings.append(booking)
        } catch {
            errorMessage = "error_generic".localized
            print("Error creating flight booking: \(error)")
        }

        isLoading = false
    }

    // MARK: - Delete Bookings

    func deleteHotelBooking(_ booking: HotelBooking) async {
        guard let bookingId = booking.id else { return }

        isLoading = true
        errorMessage = nil

        do {
            try await firebaseService.deleteHotelBooking(bookingId: bookingId)
            hotelBookings.removeAll { $0.id == bookingId }
        } catch {
            errorMessage = "error_generic".localized
            print("Error deleting hotel booking: \(error)")
        }

        isLoading = false
    }

    func deleteFlightBooking(_ booking: FlightBooking) async {
        guard let bookingId = booking.id else { return }

        isLoading = true
        errorMessage = nil

        do {
            try await firebaseService.deleteFlightBooking(bookingId: bookingId)
            flightBookings.removeAll { $0.id == bookingId }
        } catch {
            errorMessage = "error_generic".localized
            print("Error deleting flight booking: \(error)")
        }

        isLoading = false
    }

    // MARK: - Helper Methods

    func getUpcomingBookings() -> (hotels: [HotelBooking], flights: [FlightBooking]) {
        let now = Date()
        let upcomingHotels = hotelBookings.filter { $0.checkInDate > now }
        let upcomingFlights = flightBookings.filter { $0.departureTime > now }
        return (upcomingHotels, upcomingFlights)
    }

    func getTotalBookingCost() -> Double {
        let hotelCost = hotelBookings.reduce(0) { $0 + $1.totalPrice }
        let flightCost = flightBookings.reduce(0) { $0 + $1.price }
        return hotelCost + flightCost
    }
}
