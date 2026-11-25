import SwiftUI

@main
struct TsukimateApp: App {
    @State private var app = AppState()
    @State private var router = Router()

    init() {
        // `-listScreens`: print the review catalog for scripts/snap.sh and quit.
        if ProcessInfo.processInfo.arguments.contains("-listScreens") {
            MainActor.assumeIsolated { for e in ScreenCatalog.all { print("SCREEN \(e.id)") } }
            fflush(stdout); exit(0)
        }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if let id = ScreenCatalog.requested, let entry = ScreenCatalog.entry(id) {
                    entry.make(app)                       // design review / screenshots
                } else if app.onboarded || ScreenCatalog.requested == "home" {
                    RootHome()
                } else {
                    OnboardingFlow { withAnimation { app.onboarded = true } }
                }
            }
            .environment(app)
            .environment(router)
            .preferredColorScheme(.dark)
            .tint(Theme.lilac)
        }
    }
}

/// Home plus every sheet it can open.
struct RootHome: View {
    @Environment(Router.self) private var router
    @State private var model = StageModel(source: FakeReplySource())

    var body: some View {
        @Bindable var router = router
        HomeView(model: model, showAINotice: true)
            .sheet(item: $router.sheet) { RouteView(route: $0) }
    }
}
