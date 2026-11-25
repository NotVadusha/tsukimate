import Testing
import Foundation
import CoreGraphics
@testable import Tsukimate

private struct StubSource: ReplySource {
    var reply: Reply
    var fail = false
    func reply(to text: String) async throws -> Reply {
        if fail { throw URLError(.notConnectedToInternet) }
        return reply
    }
}

@Suite("Stage")
@MainActor
struct StageTests {
    let noSleep: @Sendable (Duration) async -> Void = { _ in await Task.yield() }

    @Test func typewriterCountsAndClamps() {
        #expect(Typewriter.visibleCount(of: "hello", elapsed: 0) == 0)
        #expect(Typewriter.visibleCount(of: "hello", elapsed: 0.1) == 3)
        #expect(Typewriter.visibleCount(of: "hello", elapsed: 10) == 5)
        #expect(Typewriter.visibleCount(of: "hello", elapsed: -1) == 0)
    }

    @Test func mouthClosesOnPunctuationAndEnd() {
        #expect(Typewriter.mouthFrame(lastChar: "a", tick: 0, done: false) == 1)
        #expect(Typewriter.mouthFrame(lastChar: "a", tick: 1, done: false) == 2)
        #expect(Typewriter.mouthFrame(lastChar: ".", tick: 1, done: false) == 0)
        #expect(Typewriter.mouthFrame(lastChar: "a", tick: 1, done: true) == 0)
        #expect(Typewriter.mouthFrame(lastChar: nil, tick: 1, done: false) == 0)
    }

    @Test func sendEndsAtRestAndAppendsReplyAndNote() async {
        let m = StageModel(source: StubSource(reply: Reply(text: "Hi!", expression: "happy", memorySaved: "Fri")), sleep: noSleep)
        m.draft = "by friday"
        #expect(m.pose == .listen)
        await m.send()
        #expect(m.messages.map(\.role) == [.yuki, .user, .yuki])
        #expect(m.messages.first?.isFollowup == true)
        #expect(m.messages.last?.text == "Hi!")
        #expect(m.messages.last?.savedNote == "Fri")
        #expect(m.pose == .idle)
        #expect(m.note == nil)
        #expect(m.revealing == nil)
        #expect(!m.busy)
        #expect(m.draft.isEmpty)
    }

    @Test func emptyDraftDoesNothing() async {
        let m = StageModel(source: StubSource(reply: Reply(text: "x")), sleep: noSleep)
        m.draft = "   "
        await m.send()
        #expect(m.messages.count == 1)
    }

    @Test func failedReplyShowsAppErrorNotYuki() async {
        let m = StageModel(source: StubSource(reply: Reply(text: "x"), fail: true), sleep: noSleep)
        m.draft = "hey"
        await m.send()
        #expect(m.messages.last?.role == .system)
        #expect(m.messages.last?.action == .retry)
        #expect(m.pose == .idle)
        #expect(!m.busy)
    }

    @Test func sheetUpLeansDownClimbsThenStands() async {
        let m = StageModel(source: StubSource(reply: Reply(text: "x")), sleep: noSleep)
        await m.setDetent(.medium)
        #expect(m.shownPose == .lean)
        await m.setDetent(.peek)
        #expect(m.ledge == nil)
        #expect(m.shownPose == m.pose)
    }

    @Test func layoutPutsFeetOnFloorAtAnySize() {
        for h in [852.0, 874.0, 956.0] {
            let l = StageLayout(size: CGSize(width: 400, height: h))
            let f = 0.979
            #expect(abs(l.poseTop(floorFraction: f) + l.poseHeight * f - l.floorY) < 0.001)
            #expect(l.sheetTop(.medium) < l.floorY)          // medium sheet covers the rug: she must lean, not stand
            #expect(l.floorY < l.sheetTop(.peek))            // peek sheet leaves the rug visible
            #expect(abs(l.ledgeTop(edgeFraction: 0.725, sheetTop: 500) + l.ledgeSize * 0.725 - 500) < 0.001)
        }
    }

    @Test func artMetadataParses() throws {
        let poses = #"{"idle":{"floor":0.979},"lean":{"edge":0.725},"_note":"x"}"#.data(using: .utf8)!
        let ovs = #"{"talk-mouth-half":{"pose":"talk","x":0.1,"y":0.2,"w":0.3,"h":0.1},"_note":"x"}"#.data(using: .utf8)!
        let a = try StageArt(posesJSON: poses, overlaysJSON: ovs)
        #expect(a.floor[.idle] == 0.979)
        #expect(a.edge[.lean] == 0.725)
        #expect(a.overlays[.talk]?["mouth-half"]?.name == "ov-talk-mouth-half")
        #expect(a.overlays[.talk]?["mouth-half"]?.rect == CGRect(x: 0.1, y: 0.2, width: 0.3, height: 0.1))
    }

    @Test func bundledArtHasEveryPoseAndOverlayImage() throws {
        let art = try StageArt(bundle: Bundle(for: BundleToken.self).appMainBundle)
        for p in Pose.allCases where !p.isLedge { #expect(art.floor[p] != nil, "floor missing for \(p)") }
        #expect(art.edge[.lean] != nil && art.edge[.climb] != nil)
        #expect(art.overlays.values.flatMap(\.values).count == 9)
    }
}

private final class BundleToken {}
private extension Bundle {
    /// Unit tests run inside the app host, so the app bundle is `.main`.
    var appMainBundle: Bundle { .main }
}

@Suite("Keyboard")
@MainActor
struct KeyboardTests {
    @Test func keyboardRaisesSheetSoSheLeansThenClimbsOut() async {
        let m = StageModel(source: FakeReplySource(), sleep: { _ in await Task.yield() })
        await m.setKeyboard(true)
        #expect(m.shownPose == .lean)
        await m.setDetent(.medium)
        await m.setKeyboard(false)
        #expect(m.shownPose == .lean) // still raised by the detent
        await m.setDetent(.peek)
        #expect(m.ledge == nil)
    }
}

@Suite("Crisis")
@MainActor
struct CrisisTests {
    @Test func crisisPinsCardAndCalmsYukiForTheSession() async {
        let m = StageModel(source: StubSourceForCrisis(), crisis: true, sleep: { _ in await Task.yield() })
        #expect(m.crisisPinned)
        #expect(m.pose == .calm)
        m.draft = "hi"
        await m.send()
        #expect(m.crisisPinned)          // still pinned after the next reply
        #expect(m.pose == .calm)         // rests in calm, not idle
    }
}
private struct StubSourceForCrisis: ReplySource { func reply(to text: String) async throws -> Reply { Reply(text: "I'm here.") } }

@Suite("First run")
@MainActor
struct FirstRunTests {
    @Test func nameThenChipsThenFollowupOfferSavesAndAsksForNotifications() async {
        let m = StageModel(source: FirstRunReplySource(basic: false), messages: [Message(role: .yuki, text: FirstRunReplySource.opening)], sleep: { _ in await Task.yield() })
        m.draft = "Alex"; await m.send()
        #expect(m.messages.last?.text.contains("Alex") == true)
        #expect(m.chips == FirstRunReplySource.weekChips)
        await m.sendChip("Nothing big this week")
        #expect(m.chips.first == "Yes, ask me")
        await m.sendChip("Yes, ask me")
        #expect(m.wantsNotificationAsk)
        #expect(m.messages.last?.savedNote != nil)
    }

    @Test func basicModeNeverOffersAFollowup() async {
        let m = StageModel(source: FirstRunReplySource(basic: true), sleep: { _ in await Task.yield() })
        m.draft = "Alex"; await m.send()
        await m.sendChip("Nothing big this week")
        #expect(m.chips.isEmpty)
        #expect(!m.wantsNotificationAsk)
    }
}
