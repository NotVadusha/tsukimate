import SwiftUI

@MainActor enum SettingsCatalog {
    /// Fixed "2 Apr" renewal date so screenshots stay stable.
    static let april2 = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2027, month: 4, day: 2))!

    static var entries: [ScreenEntry] {
        [
            ScreenEntry("S1", "Settings, free days") { _ in NavigationStack { SettingsView() } },
            ScreenEntry("S1-premium", "Settings, Premium") { app in
                app.membership = .premium(renews: april2)
                return NavigationStack { SettingsView() }
            },
            ScreenEntry("S1-billing", "Settings, billing problem") { app in
                app.membership = .billingRetry
                return NavigationStack { SettingsView() }
            },
            ScreenEntry("S2", "Membership, Premium") { app in
                app.membership = .premium(renews: april2)
                return NavigationStack { MembershipView() }
            },
            ScreenEntry("S2-cancelled", "Membership, cancelled") { app in
                app.membership = .cancelled(ends: april2)
                return NavigationStack { MembershipView() }
            },
            ScreenEntry("S2-restoring", "Membership, restoring") { _ in NavigationStack { MembershipView(restore: .restoring) } },
            ScreenEntry("S3", "Notifications") { _ in NavigationStack { NotificationsView() } },
            ScreenEntry("S3-denied", "Notifications, denied in iOS") { app in
                app.notificationPermission = .denied
                return NavigationStack { NotificationsView() }
            },
            ScreenEntry("S4", "Privacy & data") { _ in NavigationStack { PrivacyView() } },
            ScreenEntry("S5", "Help & safety") { _ in NavigationStack { HelpSafetyView() } },
            ScreenEntry("S6", "Delete chat history") { _ in NavigationStack { DeleteChatHistoryView() } },
            ScreenEntry("S7", "Delete account") { _ in NavigationStack { DeleteAccountView() } },
            ScreenEntry("S7-failed", "Delete account, failed") { _ in NavigationStack { DeleteAccountView(phase: .failed) } },
        ]
    }
}
