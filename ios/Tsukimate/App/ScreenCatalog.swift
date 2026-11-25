import SwiftUI

/// One renderable screen or state, for screenshots and design review.
/// Launch with `-screen <id>` (see `ios/scripts/snap.sh`) to open it directly with fixture data.
struct ScreenEntry: Identifiable {
    let id: String          // e.g. "O1", "M1-empty"
    let title: String
    let make: @MainActor (AppState) -> AnyView
}

@MainActor
enum ScreenCatalog {
    /// Each area owns its own list in its own folder, so parallel work never edits this file.
    static var all: [ScreenEntry] {
        HomeCatalog.entries + OnboardingCatalog.entries + MemoryCatalog.entries + SettingsCatalog.entries
            + PaywallCatalog.entries + GatesCatalog.entries
    }

    static func entry(_ id: String) -> ScreenEntry? { all.first { $0.id == id } }

    /// Value of `-screen` in the launch arguments, if any.
    static var requested: String? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-screen"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }
}

extension ScreenEntry {
    init<V: View>(_ id: String, _ title: String, _ make: @escaping @MainActor (AppState) -> V) {
        self.init(id: id, title: title, make: { AnyView(make($0)) })
    }
}
