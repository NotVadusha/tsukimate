import SwiftUI
import Observation

/// App-wide navigation: Home is the only root; everything else is a sheet or a full-screen cover.
enum Route: Identifiable, Hashable {
    case memory, settings, yuki, help, basicExplainer
    case paywall(PaywallContext)
    var id: Self { self }
}

@MainActor @Observable
final class Router {
    var sheet: Route?
    func open(_ route: Route) { sheet = route }
}

/// Builds the view for a route. Each destination lives in its own folder.
struct RouteView: View {
    let route: Route
    var body: some View {
        switch route {
        case .memory: NavigationStack { MemoryView() }
        case .settings: NavigationStack { SettingsView() }
        case .yuki: YukiSheet()
        case .help: NavigationStack { CrisisResourcesView() }
        case .basicExplainer: BasicModeExplainer()
        case .paywall(let c): PaywallView(context: c)
        }
    }
}
