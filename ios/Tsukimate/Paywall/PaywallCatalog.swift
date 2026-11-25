import SwiftUI

@MainActor enum PaywallCatalog {
    static var entries: [ScreenEntry] {
        [
            ScreenEntry("P1", "Premium, from Settings") { _ in PaywallView(context: .settings, basicOverride: false) },
            ScreenEntry("P1-freedays-over", "Premium, free days over") { _ in PaywallView(context: .freeDaysOver, basicOverride: false) },
            ScreenEntry("P1-limit", "Premium, daily limit") { _ in PaywallView(context: .dailyLimit, basicOverride: false) },
            ScreenEntry("P1-basic", "Premium, Basic mode") { _ in PaywallView(context: .settings, basicOverride: true) },
            ScreenEntry("P2-purchasing", "Purchase, purchasing") { _ in PurchaseStatusView(state: .purchasing) },
            ScreenEntry("P2-ask-to-buy", "Purchase, waiting for approval") { _ in PurchaseStatusView(state: .waitingForApproval) },
            ScreenEntry("P2-activating", "Purchase, activating") { _ in PurchaseStatusView(state: .activating) },
            ScreenEntry("P2-failed", "Purchase, activation failed") { _ in PurchaseStatusView(state: .activationFailed) },
            ScreenEntry("P2-done", "Purchase, done") { _ in PurchaseStatusView(state: .done) },
            ScreenEntry("P2-done-basic", "Purchase, done in Basic mode") { _ in PurchaseStatusView(state: .done, isBasic: true) },
            ScreenEntry("P2-restoring", "Restore, checking") { _ in PurchaseStatusView(state: .restoring) },
            ScreenEntry("P2-nothing-to-restore", "Restore, nothing found") { _ in PurchaseStatusView(state: .nothingToRestore) },
            ScreenEntry("P2-restored", "Restore, done") { _ in PurchaseStatusView(state: .restored) },
        ]
    }
}
