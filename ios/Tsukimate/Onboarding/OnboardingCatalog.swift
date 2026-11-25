import SwiftUI

@MainActor enum OnboardingCatalog {
    static var entries: [ScreenEntry] {
        [
            ScreenEntry("O1", "Welcome") { app in
                WelcomeView(onStart: {}, onRestore: { OnboardingModel(app: app).restore() })
            },
            ScreenEntry("O1-restore", "Welcome, Premium restored") { app in
                WelcomeView(onStart: {}, onRestore: { .restored }, restoreResult: .restored)
            },
            ScreenEntry("O2", "Adults only") { _ in AgeRangeView(onResult: { _ in }) },
            ScreenEntry("O3", "Terms & AI data") { _ in TermsView(onAgree: {}) },
            ScreenEntry("O3-declined", "Terms declined") { _ in TermsView(onAgree: {}, declined: true) },
            ScreenEntry("O4", "Sensitive topics") { _ in SensitiveTopicsView(onAnswer: { _ in }) },
            ScreenEntry("O5", "Meet Yuki") { app in
                app.mode = .companion
                return MeetYukiView(onSayHi: {})
            },
            ScreenEntry("O5-basic", "Meet Yuki, Basic") { app in
                app.mode = .basic(.ageNotShared)
                return MeetYukiView(onSayHi: {})
            },
            ScreenEntry("O6", "Notifications ask") { app in
                app.notificationPermission = .notDetermined
                return NotificationAskPreview()
            },
            ScreenEntry("O6-denied", "Notifications denied") { app in
                app.notificationPermission = .denied
                return NotificationAskPreview()
            },
        ]
    }
}
