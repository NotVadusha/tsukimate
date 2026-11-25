import UIKit
import UserNotifications
import os

/// APNs registration (mvp-spec §10 Push). Logs the hex device token and environment; with the API (T11) they go to
/// `PATCH /v1/me {apns_token, apns_env}`. Launch with `-pushSpike` to ask for permission right away (spike T1 only:
/// the product asks after the first saved plan, onboarding O6).
@MainActor
final class PushDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    #if DEBUG
    static let environment = "sandbox"      // Xcode builds talk to api.sandbox.push.apple.com
    #else
    static let environment = "production"   // TestFlight and App Store
    #endif
    private let log = Logger(subsystem: "app.tsukimate.ios", category: "push")

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        let args = ProcessInfo.processInfo.arguments
        guard !args.contains("-screen"), !args.contains("-listScreens") else { return true }  // screenshot runs stay quiet
        UNUserNotificationCenter.current().delegate = self
        if args.contains("-pushSpike") {
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                Logger(subsystem: "app.tsukimate.ios", category: "push").notice("permission granted: \(granted)")
            }
        }
        application.registerForRemoteNotifications()   // the token does not need permission; showing alerts does
        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let hex = deviceToken.map { String(format: "%02x", $0) }.joined()
        log.notice("APNS_TOKEN \(hex, privacy: .public) ENV \(Self.environment, privacy: .public)")
        print("APNS_TOKEN \(hex) ENV \(Self.environment)")
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        log.error("APNs registration failed: \(error.localizedDescription, privacy: .public)")
    }

    // Show the banner while the app is open too (otherwise iOS hides pushes for the foreground app).
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
