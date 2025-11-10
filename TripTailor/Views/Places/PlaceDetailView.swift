import SwiftUI
import MapKit

struct PlaceDetailView: View {
    @Environment(\.dismiss) var dismiss
    let place: Place

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Map Preview
                    Map(coordinateRegion: .constant(MKCoordinateRegion(
                        center: CLLocationCoordinate2D(
                            latitude: place.latitude,
                            longitude: place.longitude
                        ),
                        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                    )), annotationItems: [place]) { place in
                        MapMarker(coordinate: CLLocationCoordinate2D(
                            latitude: place.latitude,
                            longitude: place.longitude
                        ), tint: .blue)
                    }
                    .frame(height: 200)
                    .cornerRadius(15)

                    VStack(alignment: .leading, spacing: 15) {
                        // Category Badge
                        HStack {
                            Image(systemName: place.category.icon)
                            Text(place.category.rawValue)
                        }
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(15)

                        // Place Name
                        Text(place.name)
                            .font(.title)
                            .fontWeight(.bold)

                        // Address
                        if let address = place.address {
                            HStack {
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundColor(.blue)
                                Text(address)
                                    .foregroundColor(.secondary)
                            }
                        }

                        Divider()

                        // Details
                        VStack(spacing: 12) {
                            if let visitTime = place.visitTime {
                                DetailRow(
                                    icon: "clock",
                                    title: "Visit Time",
                                    value: formatTime(visitTime)
                                )
                            }

                            if let duration = place.duration {
                                DetailRow(
                                    icon: "timer",
                                    title: "Duration",
                                    value: "\(duration) minutes"
                                )
                            }

                            if let cost = place.estimatedCost {
                                DetailRow(
                                    icon: "dollarsign.circle",
                                    title: "Estimated Cost",
                                    value: "$\(Int(cost))"
                                )
                            }

                            if let rating = place.rating {
                                DetailRow(
                                    icon: "star.fill",
                                    title: "Rating",
                                    value: String(format: "%.1f", rating)
                                )
                            }
                        }

                        // Description
                        if let description = place.description {
                            Divider()

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Description")
                                    .font(.headline)

                                Text(description)
                                    .foregroundColor(.secondary)
                            }
                        }

                        // Actions
                        Divider()

                        HStack(spacing: 15) {
                            Button(action: {
                                openInMaps()
                            }) {
                                Label("Directions", systemImage: "location.fill")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }

                            Button(action: {
                                sharePlace()
                            }) {
                                Label("Share", systemImage: "square.and.arrow.up")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .foregroundColor(.blue)
                                    .cornerRadius(10)
                            }
                        }
                    }
                    .padding()
                }
            }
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

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func openInMaps() {
        let coordinate = CLLocationCoordinate2D(
            latitude: place.latitude,
            longitude: place.longitude
        )
        let mapItem = MKMapItem(placemark: MKPlacemark(coordinate: coordinate))
        mapItem.name = place.name
        mapItem.openInMaps(launchOptions: nil)
    }

    private func sharePlace() {
        // Share functionality
    }
}

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 30)

            Text(title)
                .foregroundColor(.secondary)

            Spacer()

            Text(value)
                .fontWeight(.medium)
        }
    }
}

struct PlaceDetailView_Previews: PreviewProvider {
    static var previews: some View {
        PlaceDetailView(place: Place(
            placeId: "123",
            name: "Eiffel Tower",
            address: "Champ de Mars, Paris",
            latitude: 48.8584,
            longitude: 2.2945,
            category: .attraction,
            visitTime: Date(),
            duration: 120,
            estimatedCost: 25,
            rating: 4.7,
            photoReference: nil,
            description: "The iconic iron lattice tower on the Champ de Mars in Paris, France.",
            isCustom: false,
            order: 0
        ))
    }
}
