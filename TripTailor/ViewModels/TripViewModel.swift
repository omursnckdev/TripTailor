import Foundation
import SwiftUI
import CoreLocation

@MainActor
class TripViewModel: ObservableObject {
    @Published var trips: [Trip] = []
    @Published var currentTrip: Trip?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isGenerating = false
    @Published var generationProgress: Double = 0.0

    private let firebaseService = FirebaseService.shared
    private let geminiService = GeminiService.shared
    private let placesService = GooglePlacesService.shared

    func loadUserTrips(userId: String) async {
        isLoading = true

        do {
            trips = try await firebaseService.getUserTrips(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func createTrip(
        name: String,
        cities: [City],
        startDate: Date,
        endDate: Date,
        interests: [String],
        budget: Double?,
        userId: String
    ) async {
        isGenerating = true
        generationProgress = 0.0
        errorMessage = nil

        do {
            // Generate itinerary using Gemini AI
            generationProgress = 0.3
            let itinerary = try await geminiService.generateItinerary(
                cities: cities,
                startDate: startDate,
                endDate: endDate,
                interests: interests,
                budget: budget,
                numberOfPeople: 1
            )

            generationProgress = 0.6

            // Convert itinerary to trip model
            let trip = try await convertItineraryToTrip(
                itinerary: itinerary,
                name: name,
                cities: cities,
                startDate: startDate,
                endDate: endDate,
                interests: interests,
                budget: budget,
                userId: userId
            )

            generationProgress = 0.8

            // Save trip to Firebase
            let tripId = try await firebaseService.saveTrip(trip)
            var savedTrip = trip
            savedTrip.id = tripId

            trips.insert(savedTrip, at: 0)
            currentTrip = savedTrip

            generationProgress = 1.0
        } catch {
            errorMessage = error.localizedDescription
        }

        isGenerating = false
    }

    func updateTrip(_ trip: Trip) async {
        do {
            try await firebaseService.updateTrip(trip)
            if let index = trips.firstIndex(where: { $0.id == trip.id }) {
                trips[index] = trip
            }
            currentTrip = trip
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteTrip(_ trip: Trip) async {
        guard let tripId = trip.id else { return }

        do {
            try await firebaseService.deleteTrip(tripId: tripId)
            trips.removeAll { $0.id == tripId }
            if currentTrip?.id == tripId {
                currentTrip = nil
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func movePlaceBetweenDays(place: Place, fromDayIndex: Int, toDayIndex: Int) {
        guard var trip = currentTrip,
              fromDayIndex >= 0, fromDayIndex < trip.days.count,
              toDayIndex >= 0, toDayIndex < trip.days.count else { return }

        // Remove from source day
        trip.days[fromDayIndex].places.removeAll { $0.id == place.id }

        // Add to destination day
        var updatedPlace = place
        updatedPlace.order = trip.days[toDayIndex].places.count
        trip.days[toDayIndex].places.append(updatedPlace)

        currentTrip = trip

        Task {
            await updateTrip(trip)
        }
    }

    func reorderPlaces(in dayIndex: Int, from source: IndexSet, to destination: Int) {
        guard var trip = currentTrip,
              dayIndex >= 0, dayIndex < trip.days.count else { return }

        trip.days[dayIndex].places.move(fromOffsets: source, toOffset: destination)

        // Update order
        for (index, _) in trip.days[dayIndex].places.enumerated() {
            trip.days[dayIndex].places[index].order = index
        }

        currentTrip = trip

        Task {
            await updateTrip(trip)
        }
    }

    func addPlace(to dayIndex: Int, place: Place) {
        guard var trip = currentTrip,
              dayIndex >= 0, dayIndex < trip.days.count else { return }

        var newPlace = place
        newPlace.order = trip.days[dayIndex].places.count
        trip.days[dayIndex].places.append(newPlace)

        currentTrip = trip

        Task {
            await updateTrip(trip)
        }
    }

    func removePlace(from dayIndex: Int, placeId: String) {
        guard var trip = currentTrip,
              dayIndex >= 0, dayIndex < trip.days.count else { return }

        trip.days[dayIndex].places.removeAll { $0.id == placeId }

        // Update order
        for (index, _) in trip.days[dayIndex].places.enumerated() {
            trip.days[dayIndex].places[index].order = index
        }

        currentTrip = trip

        Task {
            await updateTrip(trip)
        }
    }

    func optimizeRoute(for dayIndex: Int) async {
        guard let trip = currentTrip,
              dayIndex >= 0, dayIndex < trip.days.count else { return }

        let places = trip.days[dayIndex].places
        guard places.count > 2 else { return }

        isLoading = true

        do {
            let optimizedPlaces = try await geminiService.optimizeRoute(places: places)
            var updatedTrip = trip
            updatedTrip.days[dayIndex].places = optimizedPlaces

            currentTrip = updatedTrip
            await updateTrip(updatedTrip)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Private Methods

    private func convertItineraryToTrip(
        itinerary: ItineraryResponse,
        name: String,
        cities: [City],
        startDate: Date,
        endDate: Date,
        interests: [String],
        budget: Double?,
        userId: String
    ) async throws -> Trip {
        var days: [DayPlan] = []

        for dayItinerary in itinerary.days {
            let dayDate = Calendar.current.date(byAdding: .day, value: dayItinerary.dayNumber - 1, to: startDate) ?? startDate

            let places = try await convertPlaces(dayItinerary.places, date: dayDate)

            let dayPlan = DayPlan(
                date: dayDate,
                dayNumber: dayItinerary.dayNumber,
                places: places,
                notes: nil
            )

            days.append(dayPlan)
        }

        return Trip(
            name: name,
            cities: cities,
            startDate: startDate,
            endDate: endDate,
            budget: budget,
            currency: "USD",
            interests: interests,
            days: days,
            participants: [userId],
            createdBy: userId,
            createdAt: Date(),
            updatedAt: Date(),
            isMultiCity: cities.count > 1
        )
    }

    private func convertPlaces(_ placeItineraries: [PlaceItinerary], date: Date) async throws -> [Place] {
        var places: [Place] = []

        for (index, placeItinerary) in placeItineraries.enumerated() {
            // Try to find the place using Google Places API
            let category = PlaceCategory(rawValue: placeItinerary.category.capitalized) ?? .custom

            // Parse recommended time
            var visitTime = date
            if let timeString = placeItinerary.recommendedTime {
                let components = timeString.split(separator: ":").compactMap { Int($0) }
                if components.count == 2 {
                    visitTime = Calendar.current.date(bySettingHour: components[0], minute: components[1], second: 0, of: date) ?? date
                }
            }

            let place = Place(
                placeId: nil,
                name: placeItinerary.name,
                address: placeItinerary.address,
                latitude: 0, // Will be updated when we get actual place data
                longitude: 0,
                category: category,
                visitTime: visitTime,
                duration: placeItinerary.duration,
                estimatedCost: placeItinerary.estimatedCost,
                rating: nil,
                photoReference: nil,
                description: placeItinerary.description,
                isCustom: false,
                order: index
            )

            places.append(place)
        }

        return places
    }
}
