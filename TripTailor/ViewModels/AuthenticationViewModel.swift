import Foundation
import SwiftUI
import FirebaseAuth

@MainActor
class AuthenticationViewModel: ObservableObject {
    @Published var user: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let firebaseService = FirebaseService.shared

    init() {
        checkAuthStatus()
    }

    func checkAuthStatus() {
        if let firebaseUser = Auth.auth().currentUser {
            Task {
                do {
                    self.user = try await firebaseService.getUser(userId: firebaseUser.uid)
                    self.isAuthenticated = true
                } catch {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    func signUp(email: String, password: String, displayName: String) async {
        isLoading = true
        errorMessage = nil

        do {
            user = try await firebaseService.signUp(email: email, password: password, displayName: displayName)
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil

        do {
            user = try await firebaseService.signIn(email: email, password: password)
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func signOut() {
        do {
            try firebaseService.signOut()
            user = nil
            isAuthenticated = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func resetPassword(email: String) async {
        isLoading = true
        errorMessage = nil

        do {
            try await firebaseService.resetPassword(email: email)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func updateUserInterests(_ interests: [String]) async {
        guard let userId = user?.id else { return }

        do {
            try await firebaseService.updateUserInterests(userId: userId, interests: interests)
            user?.interests = interests
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
