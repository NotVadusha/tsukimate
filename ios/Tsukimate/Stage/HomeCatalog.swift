import SwiftUI

@MainActor enum HomeCatalog {
    static var entries: [ScreenEntry] {
        [ScreenEntry("C1", "Home, night") { _ in RootHome() }]
    }
}
