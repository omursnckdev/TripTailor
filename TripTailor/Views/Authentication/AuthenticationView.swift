import SwiftUI

struct AuthenticationView: View {
    @State private var isShowingLogin = true

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            if isShowingLogin {
                LoginView(showSignUp: $isShowingLogin)
                    .transition(.move(edge: .leading))
            } else {
                SignUpView(showSignUp: $isShowingLogin)
                    .transition(.move(edge: .trailing))
            }
        }
        .animation(.easeInOut, value: isShowingLogin)
    }
}

struct LoginView: View {
    @EnvironmentObject var viewModel: AuthenticationViewModel
    @Binding var showSignUp: Bool

    @State private var email = ""
    @State private var password = ""
    @State private var showingForgotPassword = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            VStack(spacing: 10) {
                Image(systemName: "airplane.departure")
                    .font(.system(size: 60))
                    .foregroundColor(.white)

                Text("TripTailor")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.white)

                Text("Your AI Travel Companion")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding(.bottom, 40)

            VStack(spacing: 15) {
                TextField("Email", text: $email)
                    .textFieldStyle(CustomTextFieldStyle())
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)

                SecureField("Password", text: $password)
                    .textFieldStyle(CustomTextFieldStyle())

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                Button(action: {
                    Task {
                        await viewModel.signIn(email: email, password: password)
                    }
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Sign In")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(10)
                .disabled(viewModel.isLoading)

                Button(action: {
                    showingForgotPassword = true
                }) {
                    Text("Forgot Password?")
                        .font(.subheadline)
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 30)

            Spacer()

            Button(action: {
                showSignUp = false
            }) {
                HStack {
                    Text("Don't have an account?")
                        .foregroundColor(.white)
                    Text("Sign Up")
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }
            .padding(.bottom, 30)
        }
        .sheet(isPresented: $showingForgotPassword) {
            ForgotPasswordView()
        }
    }
}

struct SignUpView: View {
    @EnvironmentObject var viewModel: AuthenticationViewModel
    @Binding var showSignUp: Bool

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var displayName = ""
    @State private var errorText = ""

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            VStack(spacing: 10) {
                Image(systemName: "airplane.departure")
                    .font(.system(size: 60))
                    .foregroundColor(.white)

                Text("Create Account")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.bottom, 40)

            VStack(spacing: 15) {
                TextField("Display Name", text: $displayName)
                    .textFieldStyle(CustomTextFieldStyle())

                TextField("Email", text: $email)
                    .textFieldStyle(CustomTextFieldStyle())
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)

                SecureField("Password", text: $password)
                    .textFieldStyle(CustomTextFieldStyle())

                SecureField("Confirm Password", text: $confirmPassword)
                    .textFieldStyle(CustomTextFieldStyle())

                if !errorText.isEmpty {
                    Text(errorText)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                Button(action: {
                    validateAndSignUp()
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Sign Up")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(10)
                .disabled(viewModel.isLoading)
            }
            .padding(.horizontal, 30)

            Spacer()

            Button(action: {
                showSignUp = true
            }) {
                HStack {
                    Text("Already have an account?")
                        .foregroundColor(.white)
                    Text("Sign In")
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }
            .padding(.bottom, 30)
        }
    }

    private func validateAndSignUp() {
        errorText = ""

        guard !displayName.isEmpty else {
            errorText = "Please enter your name"
            return
        }

        guard !email.isEmpty else {
            errorText = "Please enter your email"
            return
        }

        guard password.count >= 6 else {
            errorText = "Password must be at least 6 characters"
            return
        }

        guard password == confirmPassword else {
            errorText = "Passwords do not match"
            return
        }

        Task {
            await viewModel.signUp(email: email, password: password, displayName: displayName)
        }
    }
}

struct ForgotPasswordView: View {
    @EnvironmentObject var viewModel: AuthenticationViewModel
    @Environment(\.dismiss) var dismiss

    @State private var email = ""
    @State private var showSuccess = false

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Enter your email address and we'll send you a link to reset your password.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()

                TextField("Email", text: $email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                    .padding(.horizontal)

                if showSuccess {
                    Text("Password reset email sent!")
                        .font(.caption)
                        .foregroundColor(.green)
                }

                Button(action: {
                    Task {
                        await viewModel.resetPassword(email: email)
                        showSuccess = true
                        try? await Task.sleep(nanoseconds: 2_000_000_000)
                        dismiss()
                    }
                }) {
                    Text("Reset Password")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                .disabled(viewModel.isLoading)

                Spacer()
            }
            .navigationTitle("Forgot Password")
            .navigationBarItems(trailing: Button("Cancel") {
                dismiss()
            })
        }
    }
}

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color.white.opacity(0.9))
            .cornerRadius(10)
            .shadow(radius: 2)
    }
}

struct AuthenticationView_Previews: PreviewProvider {
    static var previews: some View {
        AuthenticationView()
            .environmentObject(AuthenticationViewModel())
    }
}
