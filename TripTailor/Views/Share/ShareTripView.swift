import SwiftUI

struct ShareTripView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    let trip: Trip

    @State private var emailToShare = ""
    @State private var shareableLink = ""
    @State private var showingCopiedAlert = false

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Current Participants")) {
                    ForEach(trip.participants, id: \.self) { participantId in
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .foregroundColor(.blue)

                            Text("Participant")
                                .font(.subheadline)

                            Spacer()

                            if participantId == trip.createdBy {
                                Text("Owner")
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.2))
                                    .foregroundColor(.blue)
                                    .cornerRadius(8)
                            }
                        }
                    }
                }

                Section(header: Text("Invite by Email")) {
                    HStack {
                        TextField("Email address", text: $emailToShare)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)

                        Button(action: {
                            sendInvitation()
                        }) {
                            Text("Send")
                                .foregroundColor(.blue)
                        }
                        .disabled(emailToShare.isEmpty)
                    }
                }

                Section(header: Text("Share Link")) {
                    HStack {
                        Text(shareableLink.isEmpty ? "Generating link..." : shareableLink)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)

                        Spacer()

                        Button(action: {
                            copyLink()
                        }) {
                            Image(systemName: "doc.on.doc")
                                .foregroundColor(.blue)
                        }
                        .disabled(shareableLink.isEmpty)
                    }

                    Button(action: {
                        shareLink()
                    }) {
                        Label("Share via...", systemImage: "square.and.arrow.up")
                    }
                    .disabled(shareableLink.isEmpty)
                }

                Section(header: Text("Permissions")) {
                    Toggle("Allow participants to edit", isOn: .constant(true))
                    Toggle("Allow participants to invite others", isOn: .constant(true))
                }
            }
            .navigationTitle("Share Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Link Copied", isPresented: $showingCopiedAlert) {
                Button("OK", role: .cancel) { }
            }
        }
        .onAppear {
            generateShareableLink()
        }
    }

    private func sendInvitation() {
        // Send email invitation
        emailToShare = ""
    }

    private func generateShareableLink() {
        // Generate a shareable link for the trip
        if let tripId = trip.id {
            shareableLink = "https://triptailor.app/trips/\(tripId)"
        }
    }

    private func copyLink() {
        UIPasteboard.general.string = shareableLink
        showingCopiedAlert = true
    }

    private func shareLink() {
        let activityVC = UIActivityViewController(
            activityItems: [shareableLink],
            applicationActivities: nil
        )

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}

struct ShareTripView_Previews: PreviewProvider {
    static var previews: some View {
        ShareTripView(trip: Trip(
            name: "Paris Trip",
            cities: [City(name: "Paris", country: "France", latitude: 48.8566, longitude: 2.3522)],
            startDate: Date(),
            endDate: Date().addingTimeInterval(7 * 24 * 60 * 60),
            budget: 2000,
            currency: "USD",
            interests: ["Food"],
            days: [],
            participants: ["user1", "user2"],
            createdBy: "user1",
            createdAt: Date(),
            updatedAt: Date(),
            isMultiCity: false
        ))
        .environmentObject(AuthenticationViewModel())
    }
}
