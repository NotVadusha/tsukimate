import Foundation
import Observation

struct Message: Identifiable, Equatable, Sendable {
    /// `.system` rows speak as the app, never as Yuki (app-screens.md principle 7).
    enum Role: Sendable { case user, yuki, system }
    enum Action: Sendable, Equatable { case premium(PaywallContext), retry }
    let id = UUID()
    let role: Role
    var text: String
    var savedNote: String? = nil
    var isFollowup = false
    var action: Action? = nil
    var day: String? = nil   // day separator shown above this message
}

/// What the server returns for one turn (subset of the spec's reply contract).
struct Reply: Sendable, Equatable {
    var text: String
    var expression: String = "neutral"
    var memorySaved: String? = nil
    /// Quick replies offered under the thread (first-run chips, yes/no).
    var chips: [String] = []
    /// A plan or requested follow-up was saved: the app may show the O6 notifications ask once.
    var followupSaved = false
}

protocol ReplySource: Sendable {
    func reply(to text: String) async throws -> Reply
}

/// Thread sheet resting positions.
enum SheetDetent: Sendable { case peek, medium }

/// Pure helpers, kept apart so tests cover them without timers.
enum Typewriter {
    static let charsPerSecond: Double = 35
    static func visibleCount(of text: String, elapsed: TimeInterval) -> Int {
        min(text.count, max(0, Int(elapsed * charsPerSecond)))
    }
    /// Mouth frame while text appears: 0 closed, 1 half, 2 open. Closed on punctuation and when done.
    static func mouthFrame(lastChar: Character?, tick: Int, done: Bool) -> Int {
        guard !done, let c = lastChar, !".,!?…".contains(c) else { return 0 }
        return [1, 2, 1, 0][tick % 4]
    }
}

@MainActor @Observable
final class StageModel {
    // Visible state
    private(set) var pose: Pose = .wave
    private(set) var messages: [Message]
    private(set) var revealing: (id: UUID, count: Int)? = nil
    private(set) var mouthFrame = 0
    private(set) var blinking = false
    private(set) var note: String? = nil
    private(set) var detent: SheetDetent = .peek
    private(set) var ledge: Pose? = nil   // .lean or .climb while she holds the sheet edge
    private(set) var busy = false
    /// C5: once shown, the crisis card stays pinned at the top of the thread for the session.
    private(set) var crisisPinned = false
    private(set) var chips: [String] = []
    /// Set when a reply saved a follow-up; HomeView shows O6 once and clears it.
    var wantsNotificationAsk = false
    var draft = "" { didSet { userTyping(!draft.isEmpty) } }

    private let source: ReplySource
    private let sleep: @Sendable (Duration) async -> Void
    private var restPose: Pose = .idle

    init(source: ReplySource,
         greeting: String = "So? How did the interview go? I want every detail.",
         messages: [Message]? = nil,
         pose: Pose = .wave,
         detent: SheetDetent = .peek,
         crisis: Bool = false,
         sleep: @escaping @Sendable (Duration) async -> Void = { try? await Task.sleep(for: $0) }) {
        self.source = source
        self.sleep = sleep
        self.messages = messages ?? [Message(role: .yuki, text: greeting, isFollowup: true, day: "Today")]
        self.pose = pose
        self.detent = detent
        if detent == .medium { ledge = .lean }
        if crisis { showCrisis() }
    }

    /// Crisis path (server decided; the card replaces Yuki's reply). Calm pose, no playful motion.
    func showCrisis() {
        crisisPinned = true
        restPose = .calm
        pose = .calm
    }

    /// The pose drawn on stage (ledge pose wins while she holds the sheet).
    var shownPose: Pose { ledge ?? pose }

    func onAppear() async {
        await sleep(.seconds(1.6))
        if pose == .wave { pose = restPose }
    }

    func userTyping(_ typing: Bool) {
        guard !busy, ledge == nil else { return }
        pose = typing ? .listen : restPose
    }

    func send() async {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !busy else { return }
        busy = true
        draft = ""
        let hadChips = !chips.isEmpty
        chips = []
        if hadChips { await updateLedge() }
        messages.append(Message(role: .user, text: text))
        pose = .think
        defer { busy = false }
        let reply: Reply
        do { reply = try await source.reply(to: text) } catch {
            messages.append(Message(role: .system, text: "Couldn't get a reply.", action: .retry))
            pose = restPose
            return
        }
        // Reply is already validated server-side; reveal it like typing (no streaming).
        var msg = Message(role: .yuki, text: reply.text)
        messages.append(msg)
        pose = .talk
        let start = Date()
        var tick = 0
        while true {
            let n = Typewriter.visibleCount(of: reply.text, elapsed: Date().timeIntervalSince(start))
            revealing = (msg.id, n)
            let done = n >= reply.text.count
            mouthFrame = Typewriter.mouthFrame(lastChar: n > 0 ? reply.text[reply.text.index(reply.text.startIndex, offsetBy: n - 1)] : nil, tick: tick, done: done)
            if done { break }
            tick += 1
            await sleep(.milliseconds(115))
        }
        revealing = nil
        mouthFrame = 0
        chips = reply.chips
        if reply.followupSaved { wantsNotificationAsk = true }
        await updateLedge()
        if reply.expression == "happy" {
            pose = .happy
            await sleep(.seconds(1.1))
        }
        if let saved = reply.memorySaved {
            msg.savedNote = saved
            if let i = messages.firstIndex(where: { $0.id == msg.id }) { messages[i] = msg }
            note = saved
            pose = .write
            await sleep(.seconds(2.2))
            note = nil
        }
        pose = restPose
    }

    private(set) var keyboardUp = false

    /// Sheet edge interaction: when the sheet rises (detent or keyboard) she ducks and leans on its edge;
    /// when it drops she grips it and climbs out.
    func setDetent(_ new: SheetDetent) async {
        guard new != detent else { return }
        detent = new
        await updateLedge()
    }

    func setKeyboard(_ up: Bool) async {
        guard up != keyboardUp else { return }
        keyboardUp = up
        await updateLedge()
    }

    private var sheetRaised: Bool { detent == .medium || keyboardUp || !chips.isEmpty }

    private func updateLedge() async {
        if sheetRaised {
            ledge = .lean
        } else if ledge != nil {
            ledge = .climb
            await sleep(.milliseconds(680))
            if !sheetRaised { ledge = nil }
        }
    }

    func setChipsForPreview(_ c: [String]) { chips = c; if !c.isEmpty { ledge = .lean } }

    func sendChip(_ text: String) async {
        draft = text
        await send()
    }

    func blink() async {
        guard shownPose != .happy, shownPose != .asleep, shownPose != .climb else { return }
        blinking = true
        await sleep(.milliseconds(140))
        blinking = false
    }

    func visibleText(of message: Message) -> String {
        guard let r = revealing, r.id == message.id else { return message.text }
        return String(message.text.prefix(r.count))
    }
}
