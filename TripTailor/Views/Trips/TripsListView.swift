import SwiftUI

struct TripsListView: View {
    @EnvironmentObject var tripViewModel: TripViewModel
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @State private var showingNewTrip = false

    var body: some View {
        NavigationView {
            ZStack {
                if tripViewModel.trips.isEmpty && !tripViewModel.isLoading {
                    EmptyTripsView(showingNewTrip: $showingNewTrip)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 15) {
                            ForEach(tripViewModel.trips) { trip in
                                NavigationLink(destination: TripDetailView(trip: trip)) {
                                    TripCardView(trip: trip)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("My Trips")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingNewTrip = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewTrip) {
                NewTripView()
            }
        }
    }
}

struct EmptyTripsView: View {
    @Binding var showingNewTrip: Bool

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "airplane.departure")
                .font(.system(size: 80))
                .foregroundColor(.gray)

            Text("No Trips Yet")
                .font(.title2)
                .fontWeight(.bold)

            Text("Start planning your next adventure with AI-powered itineraries")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button(action: {
                showingNewTrip = true
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Create Your First Trip")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .background(
                    LinearGradient(
                        colors: [Color.blue, Color.purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(10)
            }
        }
        .padding()
    }
}

struct TripCardView: View {
    let trip: Trip

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text(trip.name)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)

                    HStack(spacing: 5) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.caption)
                        Text(trip.cities.map { $0.name }.joined(separator: ", "))
                            .font(.subheadline)
                    }
                    .foregroundColor(.secondary)
                }

                Spacer()

                if trip.isMultiCity {
                    Image(systemName: "globe")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }

            Divider()

            HStack {
                HStack(spacing: 5) {
                    Image(systemName: "calendar")
                        .font(.caption)
                    Text(formatDateRange(trip.startDate, trip.endDate))
                        .font(.caption)
                }

                Spacer()

                HStack(spacing: 5) {
                    Image(systemName: "clock")
                        .font(.caption)
                    Text("\(trip.numberOfDays) days")
                        .font(.caption)
                }

                Spacer()

                if let budget = trip.budget {
                    HStack(spacing: 5) {
                        Image(systemName: "dollarsign.circle")
                            .font(.caption)
                        Text("$\(Int(budget))")
                            .font(.caption)
                    }
                }
            }
            .foregroundColor(.secondary)

            if !trip.interests.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(trip.interests.prefix(4), id: \.self) { interest in
                            Text(interest)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(15)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 2)
    }

    private func formatDateRange(_ start: Date, _ end: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"

        if Calendar.current.isDate(start, equalTo: end, toGranularity: .year) {
            return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
        } else {
            formatter.dateFormat = "MMM d, yyyy"
            return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
        }
    }
}

struct TripsListView_Previews: PreviewProvider {
    static var previews: some View {
        TripsListView()
            .environmentObject(TripViewModel())
            .environmentObject(AuthenticationViewModel())
    }
}
