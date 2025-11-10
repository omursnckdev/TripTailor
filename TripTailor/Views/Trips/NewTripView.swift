import SwiftUI

struct NewTripView: View {
    @EnvironmentObject var tripViewModel: TripViewModel
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @Environment(\.dismiss) var dismiss

    @State private var tripName = ""
    @State private var selectedCities: [City] = []
    @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(7 * 24 * 60 * 60)
    @State private var budget: String = ""
    @State private var selectedInterests: Set<String> = []
    @State private var currentStep = 0
    @State private var citySearchText = ""
    @State private var isSearching = false

    private let steps = ["Trip Details", "Destinations", "Interests", "Review"]

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Progress Bar
                ProgressView(value: Double(currentStep + 1), total: Double(steps.count))
                    .padding()

                // Content
                TabView(selection: $currentStep) {
                    TripDetailsStep(
                        tripName: $tripName,
                        startDate: $startDate,
                        endDate: $endDate,
                        budget: $budget
                    )
                    .tag(0)

                    DestinationStep(
                        selectedCities: $selectedCities,
                        searchText: $citySearchText
                    )
                    .tag(1)

                    InterestsStep(selectedInterests: $selectedInterests)
                        .tag(2)

                    ReviewStep(
                        tripName: tripName,
                        cities: selectedCities,
                        startDate: startDate,
                        endDate: endDate,
                        budget: budget,
                        interests: Array(selectedInterests)
                    )
                    .tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Navigation Buttons
                HStack {
                    if currentStep > 0 {
                        Button(action: {
                            withAnimation {
                                currentStep -= 1
                            }
                        }) {
                            Text("Back")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(10)
                        }
                    }

                    Button(action: {
                        if currentStep < steps.count - 1 {
                            withAnimation {
                                currentStep += 1
                            }
                        } else {
                            createTrip()
                        }
                    }) {
                        if tripViewModel.isGenerating {
                            ProgressView()
                        } else {
                            Text(currentStep < steps.count - 1 ? "Next" : "Generate Trip")
                                .fontWeight(.bold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canProceed ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .disabled(!canProceed || tripViewModel.isGenerating)
                }
                .padding()
            }
            .navigationTitle(steps[currentStep])
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .overlay {
                if tripViewModel.isGenerating {
                    GeneratingView(progress: tripViewModel.generationProgress)
                }
            }
        }
    }

    private var canProceed: Bool {
        switch currentStep {
        case 0: return !tripName.isEmpty && startDate < endDate
        case 1: return !selectedCities.isEmpty
        case 2: return !selectedInterests.isEmpty
        case 3: return true
        default: return false
        }
    }

    private func createTrip() {
        guard let userId = authViewModel.user?.id else { return }

        Task {
            await tripViewModel.createTrip(
                name: tripName,
                cities: selectedCities,
                startDate: startDate,
                endDate: endDate,
                interests: Array(selectedInterests),
                budget: Double(budget),
                userId: userId
            )

            if tripViewModel.errorMessage == nil {
                dismiss()
            }
        }
    }
}

struct TripDetailsStep: View {
    @Binding var tripName: String
    @Binding var startDate: Date
    @Binding var endDate: Date
    @Binding var budget: String

    var body: some View {
        Form {
            Section(header: Text("Trip Name")) {
                TextField("e.g., Summer Europe Adventure", text: $tripName)
            }

            Section(header: Text("Dates")) {
                DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                DatePicker("End Date", selection: $endDate, in: startDate..., displayedComponents: .date)
            }

            Section(header: Text("Budget (Optional)")) {
                HStack {
                    Text("$")
                    TextField("0", text: $budget)
                        .keyboardType(.decimalPad)
                }
            }
        }
    }
}

struct DestinationStep: View {
    @Binding var selectedCities: [City]
    @Binding var searchText: String

    var body: some View {
        VStack {
            if selectedCities.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "globe")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)

                    Text("Add Destinations")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("Search and add the cities you want to visit")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    // In a real implementation, this would use Google Places Autocomplete
                    Button(action: {
                        // Demo: Add sample city
                        selectedCities.append(City(
                            name: "Paris",
                            country: "France",
                            latitude: 48.8566,
                            longitude: 2.3522
                        ))
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add City")
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding()
            } else {
                List {
                    ForEach(Array(selectedCities.enumerated()), id: \.element.id) { index, city in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(city.name)
                                    .font(.headline)
                                Text(city.country)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            if selectedCities.count > 1 {
                                Text("Day \(index + 1)")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .onDelete { indexSet in
                        selectedCities.remove(atOffsets: indexSet)
                    }

                    Button(action: {
                        // Demo: Add another city
                        selectedCities.append(City(
                            name: "London",
                            country: "UK",
                            latitude: 51.5074,
                            longitude: -0.1278
                        ))
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Another City")
                        }
                    }
                }
            }
        }
    }
}

struct InterestsStep: View {
    @Binding var selectedInterests: Set<String>

    let interests = Interest.allCases

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                ForEach(interests, id: \.self) { interest in
                    InterestCard(
                        interest: interest,
                        isSelected: selectedInterests.contains(interest.rawValue)
                    )
                    .onTapGesture {
                        if selectedInterests.contains(interest.rawValue) {
                            selectedInterests.remove(interest.rawValue)
                        } else {
                            selectedInterests.insert(interest.rawValue)
                        }
                    }
                }
            }
            .padding()
        }
    }
}

struct InterestCard: View {
    let interest: Interest
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: interest.icon)
                .font(.largeTitle)
                .foregroundColor(isSelected ? .white : .blue)

            Text(interest.rawValue)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .primary)
                .multilineTextAlignment(.center)
        }
        .frame(height: 100)
        .frame(maxWidth: .infinity)
        .background(isSelected ? Color.blue : Color.blue.opacity(0.1))
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.blue, lineWidth: isSelected ? 2 : 0)
        )
    }
}

struct ReviewStep: View {
    let tripName: String
    let cities: [City]
    let startDate: Date
    let endDate: Date
    let budget: String
    let interests: [String]

    private var numberOfDays: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0 + 1
    }

    var body: some View {
        List {
            Section(header: Text("Trip Details")) {
                HStack {
                    Text("Name")
                    Spacer()
                    Text(tripName)
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text("Duration")
                    Spacer()
                    Text("\(numberOfDays) days")
                        .foregroundColor(.secondary)
                }

                if let budgetValue = Double(budget), budgetValue > 0 {
                    HStack {
                        Text("Budget")
                        Spacer()
                        Text("$\(budget)")
                            .foregroundColor(.secondary)
                    }
                }
            }

            Section(header: Text("Destinations")) {
                ForEach(cities) { city in
                    HStack {
                        Image(systemName: "mappin.circle.fill")
                            .foregroundColor(.blue)
                        Text("\(city.name), \(city.country)")
                    }
                }
            }

            Section(header: Text("Interests")) {
                ForEach(interests.prefix(10), id: \.self) { interest in
                    HStack {
                        Image(systemName: Interest.allCases.first(where: { $0.rawValue == interest })?.icon ?? "star.fill")
                            .foregroundColor(.blue)
                        Text(interest)
                    }
                }
            }
        }
    }
}

struct GeneratingView: View {
    let progress: Double

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle())
                    .frame(width: 200)

                Text("Generating your perfect itinerary...")
                    .font(.headline)
                    .foregroundColor(.white)

                Text("\(Int(progress * 100))%")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .padding(30)
            .background(Color(.systemBackground))
            .cornerRadius(20)
            .shadow(radius: 10)
        }
    }
}

struct NewTripView_Previews: PreviewProvider {
    static var previews: some View {
        NewTripView()
            .environmentObject(TripViewModel())
            .environmentObject(AuthenticationViewModel())
    }
}
