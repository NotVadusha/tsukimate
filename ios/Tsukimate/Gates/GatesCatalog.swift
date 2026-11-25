import SwiftUI

@MainActor enum GatesCatalog {
    static var entries: [ScreenEntry] {
        [
            ScreenEntry("G1", "Adults only") { _ in AdultsOnlyGate() },
            ScreenEntry("G2-age", "Basic mode, age range not shared") { _ in BasicModeExplainer(reason: .ageNotShared) },
            ScreenEntry("G2-sensitive", "Basic mode, sensitive topics off") { _ in BasicModeExplainer(reason: .sensitiveOff) },
            ScreenEntry("G2-ny", "Basic mode, New York") { _ in BasicModeExplainer(reason: .newYork) },
            ScreenEntry("G3", "Can't connect") { _ in CantConnectGate() },
            ScreenEntry("G4", "No free days on this device") { _ in NoFreeDaysGate() },
            ScreenEntry("H1", "Help now") { _ in NavigationStack { CrisisResourcesView() } },
            ScreenEntry("H1-uk", "Help now, United Kingdom") { _ in NavigationStack { CrisisResourcesView(region: "GB") } },
        ]
    }
}
