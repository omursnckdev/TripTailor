//
//  ApplePayService.swift
//  TripTailor
//
//  Created by Claude on 2025-11-10.
//

import Foundation
import PassKit
import Combine

class ApplePayService: NSObject, ObservableObject {
    static let shared = ApplePayService()

    @Published var paymentStatus: PaymentStatus = .idle
    @Published var lastError: Error?

    private var paymentController: PKPaymentAuthorizationController?
    private var completion: ((Bool, String?) -> Void)?

    enum PaymentStatus {
        case idle
        case processing
        case success
        case failed
    }

    enum ApplePayError: LocalizedError {
        case notAvailable
        case invalidAmount
        case userCancelled
        case processingFailed
        case networkError

        var errorDescription: String? {
            switch self {
            case .notAvailable:
                return "Apple Pay is not available on this device"
            case .invalidAmount:
                return "Invalid payment amount"
            case .userCancelled:
                return "Payment was cancelled"
            case .processingFailed:
                return "Payment processing failed"
            case .networkError:
                return "Network error occurred"
            }
        }
    }

    private override init() {
        super.init()
    }

    // Check if Apple Pay is available and configured
    func isApplePayAvailable() -> Bool {
        return PKPaymentAuthorizationController.canMakePayments()
    }

    // Check if user has cards set up
    func hasPaymentCards() -> Bool {
        let networks: [PKPaymentNetwork] = [.visa, .masterCard, .amex, .discover]
        return PKPaymentAuthorizationController.canMakePayments(usingNetworks: networks)
    }

    // Initiate Apple Pay payment for debt settlement
    func initiatePayment(
        to recipientName: String,
        amount: Double,
        currency: String,
        tripName: String,
        completion: @escaping (Bool, String?) -> Void
    ) {
        self.completion = completion

        guard isApplePayAvailable() else {
            lastError = ApplePayError.notAvailable
            paymentStatus = .failed
            completion(false, nil)
            return
        }

        guard amount > 0 else {
            lastError = ApplePayError.invalidAmount
            paymentStatus = .failed
            completion(false, nil)
            return
        }

        let request = createPaymentRequest(
            recipientName: recipientName,
            amount: amount,
            currency: currency,
            tripName: tripName
        )

        paymentController = PKPaymentAuthorizationController(paymentRequest: request)
        paymentController?.delegate = self
        paymentStatus = .processing

        paymentController?.present { presented in
            if !presented {
                self.paymentStatus = .failed
                self.lastError = ApplePayError.processingFailed
                completion(false, nil)
            }
        }
    }

    private func createPaymentRequest(
        recipientName: String,
        amount: Double,
        currency: String,
        tripName: String
    ) -> PKPaymentRequest {
        let request = PKPaymentRequest()

        // Merchant configuration
        request.merchantIdentifier = "merchant.com.triptailor.app" // Replace with your actual merchant ID
        request.merchantCapabilities = .capability3DS
        request.countryCode = "US"
        request.currencyCode = currency

        // Supported payment networks
        request.supportedNetworks = [.visa, .masterCard, .amex, .discover]

        // Payment summary items
        let paymentItem = PKPaymentSummaryItem(
            label: "Payment to \(recipientName) - \(tripName)",
            amount: NSDecimalNumber(value: amount)
        )

        let total = PKPaymentSummaryItem(
            label: "TripTailor",
            amount: NSDecimalNumber(value: amount)
        )

        request.paymentSummaryItems = [paymentItem, total]

        return request
    }
}

// MARK: - PKPaymentAuthorizationControllerDelegate
extension ApplePayService: PKPaymentAuthorizationControllerDelegate {
    func paymentAuthorizationControllerDidFinish(_ controller: PKPaymentAuthorizationController) {
        controller.dismiss {
            // Reset if cancelled
            if self.paymentStatus == .processing {
                self.paymentStatus = .failed
                self.lastError = ApplePayError.userCancelled
                self.completion?(false, nil)
            }
        }
    }

    func paymentAuthorizationController(
        _ controller: PKPaymentAuthorizationController,
        didAuthorizePayment payment: PKPayment,
        handler completion: @escaping (PKPaymentAuthorizationResult) -> Void
    ) {
        // Process the payment
        processPayment(payment: payment) { success, transactionId, error in
            if success, let transactionId = transactionId {
                self.paymentStatus = .success
                completion(PKPaymentAuthorizationResult(status: .success, errors: nil))
                self.completion?(true, transactionId)
            } else {
                self.paymentStatus = .failed
                self.lastError = error ?? ApplePayError.processingFailed
                let errors = error != nil ? [error!] : nil
                completion(PKPaymentAuthorizationResult(status: .failure, errors: errors))
                self.completion?(false, nil)
            }
        }
    }

    private func processPayment(
        payment: PKPayment,
        completion: @escaping (Bool, String?, Error?) -> Void
    ) {
        // In a real implementation, you would:
        // 1. Send payment.token to your payment processor (Stripe, Square, etc.)
        // 2. Process the payment on your backend
        // 3. Return the transaction ID

        // For now, we'll simulate the payment processing
        // In production, replace this with actual payment processing via Firebase Functions

        let paymentData = payment.token.paymentData
        let transactionId = UUID().uuidString

        // Simulate API call to backend
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            // In production, call your Firebase Function here
            // Example: FirebaseService.shared.processApplePayment(paymentData, transactionId)

            // For now, always succeed (in production, handle actual payment processing)
            completion(true, transactionId, nil)
        }
    }
}

// MARK: - Payment Processing via Firebase
extension ApplePayService {
    func recordPayment(
        tripId: String,
        fromUserId: String,
        toUserId: String,
        amount: Double,
        currency: String,
        transactionId: String,
        debtIds: [String]
    ) async throws -> Payment {
        let payment = Payment(
            tripId: tripId,
            fromUserId: fromUserId,
            toUserId: toUserId,
            amount: amount,
            currency: currency,
            paymentMethod: .applePay,
            status: .completed,
            date: Date(),
            transactionId: transactionId,
            debtIds: debtIds,
            createdAt: Date()
        )

        // Save to Firebase
        try await FirebaseService.shared.savePayment(payment)

        return payment
    }
}
