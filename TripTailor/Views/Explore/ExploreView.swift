import SwiftUI

struct ExploreView: View {
    @State private var searchText = ""
    @State private var selectedCategory: PlaceCategory?

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Search destinations...", text: $searchText)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .padding(.horizontal)

                    // Popular Destinations
                    SectionHeader(title: "Popular Destinations")

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(popularDestinations, id: \.name) { destination in
                                DestinationCard(destination: destination)
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Trip Ideas
                    SectionHeader(title: "Trip Ideas")

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(tripIdeas, id: \.title) { idea in
                                TripIdeaCard(idea: idea)
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Travel Tips
                    SectionHeader(title: "Travel Tips")

                    VStack(spacing: 10) {
                        ForEach(travelTips, id: \.title) { tip in
                            TravelTipRow(tip: tip)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Explore")
        }
    }

    private let popularDestinations = [
        City(name: "Paris", country: "France", latitude: 48.8566, longitude: 2.3522),
        City(name: "Tokyo", country: "Japan", latitude: 35.6762, longitude: 139.6503),
        City(name: "New York", country: "USA", latitude: 40.7128, longitude: -74.0060),
        City(name: "Barcelona", country: "Spain", latitude: 41.3851, longitude: 2.1734),
        City(name: "Dubai", country: "UAE", latitude: 25.2048, longitude: 55.2708)
    ]

    private let tripIdeas = [
        TripIdea(title: "Weekend Getaway", description: "2-3 days", icon: "calendar"),
        TripIdea(title: "Week Adventure", description: "7 days", icon: "airplane"),
        TripIdea(title: "Multi-City Tour", description: "10+ days", icon: "globe"),
        TripIdea(title: "Beach Vacation", description: "Relax & unwind", icon: "beach.umbrella")
    ]

    private let travelTips = [
        TravelTip(title: "Book flights on Tuesday", description: "Save up to 30% on airfare", icon: "airplane.circle"),
        TravelTip(title: "Use local transportation", description: "Experience the city like a local", icon: "tram.fill"),
        TravelTip(title: "Try street food", description: "Authentic and budget-friendly", icon: "fork.knife")
    ]
}

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.title2)
            .fontWeight(.bold)
            .padding(.horizontal)
    }
}

struct DestinationCard: View {
    let destination: City

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Rectangle()
                .fill(LinearGradient(
                    colors: [.blue, .purple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: 200, height: 150)
                .cornerRadius(15)
                .overlay(
                    VStack {
                        Spacer()
                        HStack {
                            VStack(alignment: .leading) {
                                Text(destination.name)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text(destination.country)
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.9))
                            }
                            Spacer()
                        }
                        .padding()
                    }
                )
        }
    }
}

struct TripIdeaCard: View {
    let idea: TripIdea

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: idea.icon)
                .font(.system(size: 40))
                .foregroundColor(.blue)

            Text(idea.title)
                .font(.headline)

            Text(idea.description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 150, height: 150)
        .background(Color(.systemGray6))
        .cornerRadius(15)
    }
}

struct TravelTipRow: View {
    let tip: TravelTip

    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: tip.icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 3) {
                Text(tip.title)
                    .font(.headline)
                Text(tip.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct TripIdea {
    let title: String
    let description: String
    let icon: String
}

struct TravelTip {
    let title: String
    let description: String
    let icon: String
}

struct ExploreView_Previews: PreviewProvider {
    static var previews: some View {
        ExploreView()
    }
}
