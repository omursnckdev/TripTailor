//
//  ApplePayButtonView.swift
//  TripTailor
//
//  Created by Claude on 2025-11-10.
//

import SwiftUI
import PassKit

struct ApplePayButtonView: View {
    let debt: ExpenseViewModel.Debt
    let trip: Trip
    let onSuccess: () -> Void

    @StateObject private var applePayService = ApplePayService.shared
    @State private var showingAlert = false
    @State private var alertMessage = ""

    var body: some View {
        Button(action: {
            initiatePayment()
        }) {
            HStack {
                Image(systemName: "apple.logo")
                Text("settle_with_apple_pay".localized)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.black)
            .foregroundColor(.white)
            .cornerRadius(8)
        }
        .disabled(!applePayService.isApplePayAvailable())
        .alert("Payment Status", isPresented: $showingAlert) {
            Button("ok".localized, role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }

    private func initiatePayment() {
        guard let creditorId = debt.creditor,
              let debtorId = debt.debtor else {
            return
        }

        // Get creditor name (recipient)
        let recipientName = trip.participants.first(where: { $0 == creditorId }) ?? "User"

        applePayService.initiatePayment(
            to: recipientName,
            amount: debt.amount,
            currency: debt.currency,
            tripName: trip.name
        ) { success, transactionId in
            if success, let transactionId = transactionId {
                // Record payment in Firebase
                Task {
                    do {
                        _ = try await applePayService.recordPayment(
                            tripId: trip.id ?? "",
                            fromUserId: debtorId,
                            toUserId: creditorId,
                            amount: debt.amount,
                            currency: debt.currency,
                            transactionId: transactionId,
                            debtIds: [] // You can track specific debt IDs if needed
                        )

                        await MainActor.run {
                            alertMessage = "payment_successful".localized
                            showingAlert = true
                            onSuccess()
                        }
                    } catch {
                        await MainActor.run {
                            alertMessage = "payment_failed".localized + ": \(error.localizedDescription)"
                            showingAlert = true
                        }
                    }
                }
            } else {
                alertMessage = applePayService.lastError?.localizedDescription ?? "payment_failed".localized
                showingAlert = true
            }
        }
    }
}

// Standard Apple Pay button using PKPaymentButton (native)
struct NativeApplePayButton: UIViewRepresentable {
    var action: () -> Void

    func makeUIView(context: Context) -> PKPaymentButton {
        let button = PKPaymentButton(paymentButtonType: .plain, paymentButtonStyle: .black)
        button.addTarget(context.coordinator, action: #selector(Coordinator.buttonTapped), for: .touchUpInside)
        return button
    }

    func updateUIView(_ uiView: PKPaymentButton, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(action: action)
    }

    class Coordinator: NSObject {
        var action: () -> Void

        init(action: @escaping () -> Void) {
            self.action = action
        }

        @objc func buttonTapped() {
            action()
        }
    }
}
