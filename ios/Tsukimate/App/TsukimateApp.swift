import SwiftUI

@main
struct TsukimateApp: App {
    @UIApplicationDelegateAdaptor(PushDelegate.self) private var push
    @State private var app = AppState()
    @State private var router = Router()

    init() {
        // `-listScreens`: print the review catalog for scripts/snap.sh and quit.
        if ProcessInfo.processInfo.arguments.contains("-listScreens") {
            MainActor.assumeIsolated { for e in ScreenCatalog.all { print("SCREEN \(e.id)") } }
            fflush(stdout); exit(0)
        }
        // Navigation titles in SF Pro Rounded, like the rest of the app's headings.
        let rounded = { (style: UIFont.TextStyle, weight: UIFont.Weight) -> UIFont in
            let base = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: style).pointSize, weight: weight)
            return UIFont(descriptor: base.fontDescriptor.withDesign(.rounded) ?? base.fontDescriptor, size: 0)
        }
        UINavigationBar.appearance().largeTitleTextAttributes = [.font: rounded(.largeTitle, .bold)]
        UINavigationBar.appearance().titleTextAttributes = [.font: rounded(.headline, .semibold)]
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if let id = ScreenCatalog.requested, let entry = ScreenCatalog.entry(id) {
                    entry.make(app)                       // design review / screenshots
                } else if app.onboarded || ScreenCatalog.requested == "home" {
                    RootHome(firstRun: app.firstChat, basic: app.isBasic)
                } else {
                    OnboardingFlow { app.firstChat = true; withAnimation { app.onboarded = true } }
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
    @State private var model: StageModel

    /// After onboarding the first chat is scripted (name → week → chips); otherwise a normal session.
    init(firstRun: Bool = false, basic: Bool = false) {
        _model = State(initialValue: firstRun
            ? StageModel(source: FirstRunReplySource(basic: basic), messages: [Message(role: .yuki, text: FirstRunReplySource.opening, day: "Today")])
            : StageModel(source: FakeReplySource()))
    }

    var body: some View {
        @Bindable var router = router
        HomeView(model: model, showAINotice: true)
            .sheet(item: $router.sheet) { RouteView(route: $0) }
    }
}
