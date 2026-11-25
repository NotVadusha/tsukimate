import SwiftUI

@main
struct TsukimateApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView(model: StageModel(source: FakeReplySource()))
                .preferredColorScheme(.dark)
        }
    }
}
