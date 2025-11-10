import SwiftUI
import MapKit

struct MapView: View {
    @Environment(\.dismiss) var dismiss
    let trip: Trip

    @State private var region: MKCoordinateRegion
    @State private var selectedDay: DayPlan?

    init(trip: Trip) {
        self.trip = trip

        // Initialize map region based on first city
        if let firstCity = trip.cities.first {
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(
                    latitude: firstCity.latitude,
                    longitude: firstCity.longitude
                ),
                span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
            ))
        } else {
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
                span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
            ))
        }
    }

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                Map(coordinateRegion: $region, annotationItems: allPlaces) { place in
                    MapAnnotation(coordinate: CLLocationCoordinate2D(
                        latitude: place.latitude,
                        longitude: place.longitude
                    )) {
                        PlaceMarker(place: place)
                    }
                }
                .ignoresSafeArea()

                // Day selector overlay
                if !trip.days.isEmpty {
                    VStack {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(trip.days) { day in
                                    Button(action: {
                                        selectedDay = day
                                        focusOnDay(day)
                                    }) {
                                        Text("Day \(day.dayNumber)")
                                            .font(.caption)
                                            .padding(.horizontal, 15)
                                            .padding(.vertical, 8)
                                            .background(selectedDay?.id == day.id ? Color.blue : Color.white)
                                            .foregroundColor(selectedDay?.id == day.id ? .white : .blue)
                                            .cornerRadius(20)
                                    }
                                }
                            }
                            .padding()
                        }
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(15)
                        .padding()
                    }
                }
            }
            .navigationTitle("Trip Map")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var allPlaces: [Place] {
        trip.days.flatMap { $0.places }
    }

    private func focusOnDay(_ day: DayPlan) {
        guard !day.places.isEmpty else { return }

        let coordinates = day.places.map {
            CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
        }

        let minLat = coordinates.map { $0.latitude }.min() ?? 0
        let maxLat = coordinates.map { $0.latitude }.max() ?? 0
        let minLon = coordinates.map { $0.longitude }.min() ?? 0
        let maxLon = coordinates.map { $0.longitude }.max() ?? 0

        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )

        let span = MKCoordinateSpan(
            latitudeDelta: max(0.01, (maxLat - minLat) * 1.5),
            longitudeDelta: max(0.01, (maxLon - minLon) * 1.5)
        )

        withAnimation {
            region = MKCoordinateRegion(center: center, span: span)
        }
    }
}

struct PlaceMarker: View {
    let place: Place

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: place.category.icon)
                .foregroundColor(.white)
                .padding(8)
                .background(Color.blue)
                .clipShape(Circle())

            Image(systemName: "arrowtriangle.down.fill")
                .foregroundColor(.blue)
                .offset(y: -4)
        }
    }
}

struct MapView_Previews: PreviewProvider {
    static var previews: some View {
        MapView(trip: Trip(
            name: "Paris Trip",
            cities: [City(name: "Paris", country: "France", latitude: 48.8566, longitude: 2.3522)],
            startDate: Date(),
            endDate: Date().addingTimeInterval(7 * 24 * 60 * 60),
            budget: 2000,
            currency: "USD",
            interests: ["Food"],
            days: [],
            participants: ["user1"],
            createdBy: "user1",
            createdAt: Date(),
            updatedAt: Date(),
            isMultiCity: false
        ))
    }
}
