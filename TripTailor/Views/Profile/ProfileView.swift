import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @EnvironmentObject var tripViewModel: TripViewModel

    @State private var showingSettings = false
    @State private var showingInterests = false

    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack(spacing: 15) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)

                        VStack(alignment: .leading, spacing: 5) {
                            Text(authViewModel.user?.displayName ?? "User")
                                .font(.title2)
                                .fontWeight(.bold)

                            Text(authViewModel.user?.email ?? "")
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            if authViewModel.user?.isPremium == true {
                                HStack {
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                    Text("Premium")
                                        .font(.caption)
                                        .foregroundColor(.yellow)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 10)
                }

                Section(header: Text("Statistics")) {
                    HStack {
                        Image(systemName: "airplane")
                            .foregroundColor(.blue)
                        Text("Total Trips")
                        Spacer()
                        Text("\(tripViewModel.trips.count)")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Image(systemName: "mappin")
                            .foregroundColor(.blue)
                        Text("Places Visited")
                        Spacer()
                        Text("\(totalPlacesVisited)")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Image(systemName: "globe")
                            .foregroundColor(.blue)
                        Text("Countries")
                        Spacer()
                        Text("\(uniqueCountries)")
                            .foregroundColor(.secondary)
                    }
                }

                Section(header: Text("Preferences")) {
                    Button(action: { showingInterests = true }) {
                        HStack {
                            Image(systemName: "star.circle")
                                .foregroundColor(.blue)
                            Text("Interests")
                            Spacer()
                            Text("\(authViewModel.user?.interests.count ?? 0) selected")
                                .foregroundColor(.secondary)
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }

                    NavigationLink(destination: Text("Settings View")) {
                        HStack {
                            Image(systemName: "gear")
                                .foregroundColor(.blue)
                            Text("Settings")
                        }
                    }
                }

                Section {
                    if authViewModel.user?.isPremium != true {
                        Button(action: {
                            // Navigate to subscription
                        }) {
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text("Upgrade to Premium")
                                    .foregroundColor(.yellow)
                            }
                        }
                    }

                    Button(action: {
                        authViewModel.signOut()
                    }) {
                        HStack {
                            Image(systemName: "arrow.right.square")
                                .foregroundColor(.red)
                            Text("Sign Out")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showingInterests) {
                InterestsSelectionView()
            }
        }
    }

    private var totalPlacesVisited: Int {
        tripViewModel.trips.flatMap { $0.days.flatMap { $0.places } }.count
    }

    private var uniqueCountries: Int {
        Set(tripViewModel.trips.flatMap { $0.cities.map { $0.country } }).count
    }
}

struct InterestsSelectionView: View {
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @Environment(\.dismiss) var dismiss

    @State private var selectedInterests: Set<String> = []

    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                    ForEach(Interest.allCases, id: \.self) { interest in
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
            .navigationTitle("Your Interests")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveInterests()
                    }
                }
            }
        }
        .onAppear {
            selectedInterests = Set(authViewModel.user?.interests ?? [])
        }
    }

    private func saveInterests() {
        Task {
            await authViewModel.updateUserInterests(Array(selectedInterests))
            dismiss()
        }
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .environmentObject(AuthenticationViewModel())
            .environmentObject(TripViewModel())
    }
}
