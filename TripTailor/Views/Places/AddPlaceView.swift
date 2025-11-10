import SwiftUI

struct AddPlaceView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var tripViewModel: TripViewModel
    let dayIndex: Int

    @State private var placeName = ""
    @State private var address = ""
    @State private var selectedCategory: PlaceCategory = .custom
    @State private var visitTime = Date()
    @State private var duration = ""
    @State private var estimatedCost = ""
    @State private var notes = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Place Information")) {
                    TextField("Place Name", text: $placeName)

                    TextField("Address (Optional)", text: $address)

                    Picker("Category", selection: $selectedCategory) {
                        ForEach(PlaceCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }
                }

                Section(header: Text("Timing")) {
                    DatePicker("Visit Time", selection: $visitTime, displayedComponents: .hourAndMinute)

                    HStack {
                        Text("Duration (minutes)")
                        Spacer()
                        TextField("60", text: $duration)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section(header: Text("Cost")) {
                    HStack {
                        Text("Estimated Cost ($)")
                        Spacer()
                        TextField("0", text: $estimatedCost)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section(header: Text("Notes (Optional)")) {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Add Place")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addPlace()
                    }
                    .disabled(placeName.isEmpty)
                }
            }
        }
    }

    private func addPlace() {
        let place = Place(
            placeId: nil,
            name: placeName,
            address: address.isEmpty ? nil : address,
            latitude: 0, // Would be filled with actual coordinates
            longitude: 0,
            category: selectedCategory,
            visitTime: visitTime,
            duration: Int(duration),
            estimatedCost: Double(estimatedCost),
            rating: nil,
            photoReference: nil,
            description: notes.isEmpty ? nil : notes,
            isCustom: true,
            order: 0
        )

        tripViewModel.addPlace(to: dayIndex, place: place)
        dismiss()
    }
}

struct AddPlaceView_Previews: PreviewProvider {
    static var previews: some View {
        AddPlaceView(dayIndex: 0)
            .environmentObject(TripViewModel())
    }
}
