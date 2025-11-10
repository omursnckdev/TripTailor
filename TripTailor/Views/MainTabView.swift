import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @EnvironmentObject var tripViewModel: TripViewModel

    var body: some View {
        TabView {
            TripsListView()
                .tabItem {
                    Label("Trips", systemImage: "airplane")
                }

            ExploreView()
                .tabItem {
                    Label("Explore", systemImage: "globe")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
        }
        .onAppear {
            if let userId = authViewModel.user?.id {
                Task {
                    await tripViewModel.loadUserTrips(userId: userId)
                }
            }
        }
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
            .environmentObject(AuthenticationViewModel())
            .environmentObject(TripViewModel())
    }
}
