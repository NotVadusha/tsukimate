import SwiftUI

/// Home (C1) states and C2–C5 for screenshots and design review.
@MainActor enum HomeCatalog {
    private static func home(_ model: StageModel, room: RoomTime = .night, notice: Bool = false) -> some View {
        HomeWithSheets(model: model, room: room, notice: notice)
    }
    private static let convo: [Message] = [
        Message(role: .yuki, text: "So? How did the interview go? I want every detail.", isFollowup: true, day: "Today 9:12"),
        Message(role: .user, text: "i think well?? dana laughed at my joke about the roadmap"),
        Message(role: .yuki, text: "Of course she did. That joke was good on Wednesday too 😌"),
        Message(role: .user, text: "they said by next friday"),
        Message(role: .yuki, text: "Friday, then. I'm asking you Friday.", savedNote: "Reply from Northwind · Fri"),
    ]
    private static func m(_ messages: [Message]? = nil, pose: Pose = .idle, detent: SheetDetent = .peek, crisis: Bool = false) -> StageModel {
        StageModel(source: FakeReplySource(), messages: messages ?? convo, pose: pose, detent: detent, crisis: crisis)
    }

    static var entries: [ScreenEntry] {
        [
            ScreenEntry("C1", "Home, night") { _ in home(m(pose: .wave)) },
            ScreenEntry("C1-day", "Home, morning") { _ in
                home(m([Message(role: .yuki, text: "Morning! Northwind at 2. Want one last run of your \"why us\" answer?", day: "Today 9:41")], pose: .talk), room: .day, notice: true)
            },
            ScreenEntry("C1-notice", "AI notice at session start") { _ in home(m([convo[0]]), notice: true) },
            ScreenEntry("C1-raised", "Thread raised, Yuki leans") { _ in home(m(detent: .medium)) },
            ScreenEntry("C1-think", "Waiting for reply") { _ in home(m(Array(convo.prefix(4)), pose: .think)) },
            ScreenEntry("C1-write", "Memory saved") { _ in home(m(pose: .write)) },
            ScreenEntry("C1-quiet", "Quiet hours") { _ in home(m([convo[4]], pose: .asleep), room: .quiet) },
            ScreenEntry("C1-error", "Reply failed") { _ in
                home(m(Array(convo.prefix(4)) + [Message(role: .system, text: "Couldn't get a reply.", action: .retry)]))
            },
            ScreenEntry("C1-busy", "Budget busy") { _ in
                home(m(Array(convo.prefix(4)) + [Message(role: .system, text: "Tsukimate is busy. Chat is back by 01:00.")]))
            },
            ScreenEntry("C1-counter", "Messages left") { app in app.messagesToday = 26; return home(m()) },
            ScreenEntry("C1-limit", "Daily limit") { app in app.messagesToday = 30; return home(m()) },
            ScreenEntry("C1-freedays", "Free days over") { app in app.membership = .freeDaysOver; return home(m()) },
            ScreenEntry("C1-basic", "Basic mode") { app in app.mode = .basic(.sensitiveOff); return home(m()) },
            ScreenEntry("C1-ny", "New York") { app in app.mode = .basic(.newYork); return home(m()) },
            ScreenEntry("C1-crisis", "Crisis card pinned") { _ in
                home(m([Message(role: .user, text: "i don't really see the point anymore", day: "Today 23:12")], pose: .calm, crisis: true), room: .night)
            },
            ScreenEntry("C1-firstrun", "First chat, week chips") { app in
                let model = StageModel(source: FirstRunReplySource(basic: false), messages: [
                    Message(role: .yuki, text: FirstRunReplySource.opening, day: "Today"),
                    Message(role: .user, text: "Alex"),
                    Message(role: .yuki, text: "Nice to meet you, Alex. So — what does your week look like?"),
                ], pose: .idle)
                model.setChipsForPreview(FirstRunReplySource.weekChips)
                return HomeWithSheets(model: model, notice: true)
            },
            // Landing phones (design/drafts/landing-c.html): same story as the page copy.
            ScreenEntry("L-mon", "Landing: Monday, plan saved") { _ in
                home(m([
                    Message(role: .user, text: "final interview at northwind on thursday at 2 😭", day: "Today 10:12"),
                    Message(role: .yuki, text: "Final round!! Is it with Dana, the team lead you liked?"),
                    Message(role: .user, text: "yes. scared of the \"why us\" question"),
                    Message(role: .yuki, text: "Then that's the one we prepare. You have three days.", savedNote: "Interview · Thu 2:00 pm"),
                ], pose: .write), room: .day)
            },
            ScreenEntry("L-thu", "Landing: Thursday follow-up") { _ in
                home(m([Message(role: .yuki, text: "So? How did it go? I want every detail.", isFollowup: true, day: "Today 19:30")], pose: .happy))
            },
            ScreenEntry("C2", "About Yuki") { _ in YukiSheet() },
            ScreenEntry("C4", "Report message") { _ in ReportSheet(message: convo[2], reason: "Wrong or made up", phase: .editing) },
            ScreenEntry("C4-failed", "Report failed") { _ in ReportSheet(message: convo[2], reason: "Harmful", phase: .failed) },
        ]
    }
}

/// Home with the app's sheets wired, for catalog entries.
struct HomeWithSheets: View {
    @Environment(Router.self) private var router
    @State var model: StageModel
    var room: RoomTime = .night
    var notice = false
    var body: some View {
        @Bindable var router = router
        HomeView(model: model, room: room, showAINotice: notice)
            .sheet(item: $router.sheet) { RouteView(route: $0) }
    }
}
