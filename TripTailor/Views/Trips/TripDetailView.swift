import SwiftUI

struct TripDetailView: View {
    @EnvironmentObject var tripViewModel: TripViewModel
    @State var trip: Trip
    @State private var selectedDayIndex = 0
    @State private var showingExpenses = false
    @State private var showingMap = false
    @State private var showingShare = false
    @State private var showingExport = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                TripHeaderView(trip: trip)

                // Quick Stats
                QuickStatsView(trip: trip)

                // Day Selector
                DaySelector(
                    days: trip.days,
                    selectedIndex: $selectedDayIndex
                )

                // Day Plan
                if !trip.days.isEmpty && selectedDayIndex < trip.days.count {
                    DayPlanView(
                        day: trip.days[selectedDayIndex],
                        dayIndex: selectedDayIndex,
                        trip: trip
                    )
                }
            }
            .padding()
        }
        .navigationTitle(trip.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showingMap = true }) {
                        Label("View on Map", systemImage: "map")
                    }

                    Button(action: { showingExpenses = true }) {
                        Label("Expenses", systemImage: "dollarsign.circle")
                    }

                    Button(action: { showingShare = true }) {
                        Label("Share Trip", systemImage: "person.2")
                    }

                    Button(action: { showingExport = true }) {
                        Label("Export PDF", systemImage: "square.and.arrow.up")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingExpenses) {
            ExpensesView(trip: trip)
        }
        .sheet(isPresented: $showingMap) {
            MapView(trip: trip)
        }
        .sheet(isPresented: $showingShare) {
            ShareTripView(trip: trip)
        }
        .sheet(isPresented: $showingExport) {
            ExportPDFView(trip: trip)
        }
        .onAppear {
            tripViewModel.currentTrip = trip
        }
    }
}

struct TripHeaderView: View {
    let trip: Trip

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading) {
                    ForEach(trip.cities) { city in
                        HStack {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundColor(.blue)
                            Text("\(city.name), \(city.country)")
                                .font(.headline)
                        }
                    }
                }

                Spacer()

                if trip.isMultiCity {
                    Image(systemName: "globe")
                        .font(.title)
                        .foregroundColor(.blue)
                }
            }

            HStack {
                Label(formatDateRange(trip.startDate, trip.endDate), systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Spacer()

                if let budget = trip.budget {
                    Label("$\(Int(budget))", systemImage: "dollarsign.circle")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(15)
    }

    private func formatDateRange(_ start: Date, _ end: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
    }
}

struct QuickStatsView: View {
    let trip: Trip

    var body: some View {
        HStack(spacing: 15) {
            StatCard(
                title: "Days",
                value: "\(trip.numberOfDays)",
                icon: "calendar"
            )

            StatCard(
                title: "Places",
                value: "\(trip.days.flatMap { $0.places }.count)",
                icon: "mappin"
            )

            if let budget = trip.budget {
                StatCard(
                    title: "Budget",
                    value: "$\(Int(budget))",
                    icon: "dollarsign"
                )
            }

            StatCard(
                title: "Travelers",
                value: "\(trip.participants.count)",
                icon: "person.2"
            )
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .foregroundColor(.blue)
            Text(value)
                .font(.headline)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct DaySelector: View {
    let days: [DayPlan]
    @Binding var selectedIndex: Int

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                    DayTab(
                        dayNumber: day.dayNumber,
                        isSelected: selectedIndex == index
                    )
                    .onTapGesture {
                        withAnimation {
                            selectedIndex = index
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct DayTab: View {
    let dayNumber: Int
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 5) {
            Text("Day")
                .font(.caption)
            Text("\(dayNumber)")
                .font(.headline)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 20)
        .background(isSelected ? Color.blue : Color(.systemGray6))
        .foregroundColor(isSelected ? .white : .primary)
        .cornerRadius(10)
    }
}

struct DayPlanView: View {
    @EnvironmentObject var tripViewModel: TripViewModel
    let day: DayPlan
    let dayIndex: Int
    let trip: Trip

    @State private var showingAddPlace = false

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text(formatDate(day.date))
                    .font(.title3)
                    .fontWeight(.bold)

                Spacer()

                Menu {
                    Button(action: {
                        Task {
                            await tripViewModel.optimizeRoute(for: dayIndex)
                        }
                    }) {
                        Label("Optimize Route", systemImage: "arrow.triangle.swap")
                    }

                    Button(action: { showingAddPlace = true }) {
                        Label("Add Place", systemImage: "plus.circle")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                }
            }

            if !day.places.isEmpty {
                ForEach(Array(day.places.enumerated()), id: \.element.id) { index, place in
                    PlaceCardView(
                        place: place,
                        dayIndex: dayIndex,
                        isFirst: index == 0,
                        isLast: index == day.places.count - 1
                    )
                }
            } else {
                EmptyDayView(dayIndex: dayIndex)
            }
        }
        .sheet(isPresented: $showingAddPlace) {
            AddPlaceView(dayIndex: dayIndex)
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }
}

struct PlaceCardView: View {
    @EnvironmentObject var tripViewModel: TripViewModel
    let place: Place
    let dayIndex: Int
    let isFirst: Bool
    let isLast: Bool

    @State private var showingDetails = false

    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            // Timeline
            VStack(spacing: 0) {
                if !isFirst {
                    Rectangle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 2, height: 20)
                }

                Circle()
                    .fill(Color.blue)
                    .frame(width: 12, height: 12)

                if !isLast {
                    Rectangle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 2, height: 60)
                }
            }
            .padding(.top, 5)

            // Content
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: place.category.icon)
                        .foregroundColor(.blue)

                    Text(place.name)
                        .font(.headline)

                    Spacer()

                    Menu {
                        Button(role: .destructive, action: {
                            tripViewModel.removePlace(from: dayIndex, placeId: place.id)
                        }) {
                            Label("Remove", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .foregroundColor(.gray)
                    }
                }

                if let address = place.address {
                    HStack {
                        Image(systemName: "mappin")
                            .font(.caption)
                        Text(address)
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                }

                HStack {
                    if let visitTime = place.visitTime {
                        Label(formatTime(visitTime), systemImage: "clock")
                            .font(.caption)
                    }

                    if let duration = place.duration {
                        Label("\(duration) min", systemImage: "timer")
                            .font(.caption)
                    }

                    if let cost = place.estimatedCost {
                        Label("$\(Int(cost))", systemImage: "dollarsign.circle")
                            .font(.caption)
                    }
                }
                .foregroundColor(.secondary)

                if let description = place.description {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .onTapGesture {
            showingDetails = true
        }
        .sheet(isPresented: $showingDetails) {
            PlaceDetailView(place: place)
        }
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct EmptyDayView: View {
    let dayIndex: Int

    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 40))
                .foregroundColor(.gray)

            Text("No places added yet")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct TripDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            TripDetailView(trip: Trip(
                name: "Paris Adventure",
                cities: [City(name: "Paris", country: "France", latitude: 48.8566, longitude: 2.3522)],
                startDate: Date(),
                endDate: Date().addingTimeInterval(7 * 24 * 60 * 60),
                budget: 2000,
                currency: "USD",
                interests: ["Food", "Art", "History"],
                days: [],
                participants: ["user1"],
                createdBy: "user1",
                createdAt: Date(),
                updatedAt: Date(),
                isMultiCity: false
            ))
            .environmentObject(TripViewModel())
        }
    }
}
