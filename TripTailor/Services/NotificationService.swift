import Foundation
import UserNotifications
import FirebaseMessaging

class NotificationService: NSObject {
    static let shared = NotificationService()

    private override init() {
        super.init()
    }

    func requestAuthorization() async throws -> Bool {
        let center = UNUserNotificationCenter.current()

        let settings = await center.notificationSettings()

        switch settings.authorizationStatus {
        case .authorized, .provisional:
            return true
        case .notDetermined:
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        case .denied:
            return false
        @unknown default:
            return false
        }
    }

    func scheduleLocalNotification(
        title: String,
        body: String,
        date: Date,
        identifier: String
    ) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: date
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        try await UNUserNotificationCenter.current().add(request)
    }

    func scheduleTripReminders(for trip: Trip) async throws {
        // Day before trip starts
        let dayBefore = Calendar.current.date(byAdding: .day, value: -1, to: trip.startDate) ?? trip.startDate

        try await scheduleLocalNotification(
            title: "Trip Starting Tomorrow!",
            body: "Your trip to \(trip.cities.first?.name ?? "your destination") starts tomorrow. Get ready!",
            date: dayBefore,
            identifier: "trip-\(trip.id ?? "")-reminder"
        )

        // Morning of each day
        for (index, day) in trip.days.enumerated() {
            let morningTime = Calendar.current.date(
                bySettingHour: 8,
                minute: 0,
                second: 0,
                of: day.date
            ) ?? day.date

            try await scheduleLocalNotification(
                title: "Day \(index + 1) Itinerary",
                body: "You have \(day.places.count) places to visit today!",
                date: morningTime,
                identifier: "trip-\(trip.id ?? "")-day-\(index)"
            )
        }

        // Before each place visit
        for day in trip.days {
            for place in day.places {
                if let visitTime = place.visitTime {
                    let reminderTime = Calendar.current.date(
                        byAdding: .minute,
                        value: -30,
                        to: visitTime
                    ) ?? visitTime

                    try await scheduleLocalNotification(
                        title: "Upcoming: \(place.name)",
                        body: "Your visit is scheduled in 30 minutes",
                        date: reminderTime,
                        identifier: "place-\(place.id)-reminder"
                    )
                }
            }
        }
    }

    func cancelTripNotifications(for tripId: String) async {
        let center = UNUserNotificationCenter.current()
        let allPending = await center.pendingNotificationRequests()

        let tripNotifications = allPending
            .filter { $0.identifier.contains("trip-\(tripId)") }
            .map { $0.identifier }

        center.removePendingNotificationRequests(withIdentifiers: tripNotifications)
    }

    func setupFCM() {
        Messaging.messaging().delegate = self
    }

    func sendPushNotification(
        to userId: String,
        title: String,
        body: String,
        data: [String: Any]
    ) async throws {
        // This would typically be done through Firebase Cloud Functions
        // Server-side implementation needed
    }
}

extension NotificationService: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let token = fcmToken else { return }

        // Save FCM token to Firestore for the current user
        Task {
            // FirebaseService.shared.updateUserFCMToken(token)
        }
    }
}

extension NotificationService: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo

        // Handle notification tap
        // Navigate to relevant screen based on userInfo

        completionHandler()
    }
}
