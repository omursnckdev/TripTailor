import SwiftUI
import FirebaseCore

@main
struct TripTailorApp: App {

    @StateObject private var authViewModel = AuthenticationViewModel()
    @StateObject private var tripViewModel = TripViewModel()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .environmentObject(tripViewModel)
        }
    }
}
