import Foundation
import Observation

/// Fake app/account state for the UI build. The real values come from `/v1/me` later (mvp-spec §6).
/// shortcut: everything is local and in-memory; swap for API-backed models when the worker exists.
@MainActor @Observable
final class AppState {
    enum Mode: Equatable { case companion, basic(BasicReason) }
    enum BasicReason: Equatable { case ageNotShared, sensitiveOff, newYork }
    enum Membership: Equatable {
        case freeDays(left: Int)
        case freeDaysOver
        case premium(renews: Date)
        case cancelled(ends: Date)
        case billingRetry
        case expired
        case refunded
    }
    enum NotificationPermission: Equatable { case notDetermined, allowed, denied }
    enum RomanceMode: String, CaseIterable, Identifiable { case friend = "Friend", sweeter = "Something sweeter"; var id: String { rawValue } }

    var onboarded = false
    var firstChat = false
    var mode: Mode = .companion
    var membership: Membership = .freeDays(left: 9)
    var romance: RomanceMode = .friend
    var notificationPermission: NotificationPermission = .notDetermined
    var followupsOn = true
    var quietStart = DateComponents(hour: 22, minute: 0)
    var quietEnd = DateComponents(hour: 9, minute: 0)
    var usageStats = false
    var sensitiveTopics = true
    var aiDataConsent = true
    var messagesToday = 4
    var dailyCap = 30
    var region = "US"
    var memories: [Memory] = Fixtures.memories

    var isBasic: Bool { if case .basic = mode { return true } else { return false } }
    var isPremium: Bool { if case .premium = membership { return true }; if case .cancelled = membership { return true }; return false }
}

struct Memory: Identifiable, Equatable, Hashable {
    enum Kind: Hashable { case plan(date: Date, followup: FollowupStatus), person, like, life }
    enum FollowupStatus: Hashable { case scheduled(Date), notificationsOff, needsPremium, followupsOff, none }
    let id = UUID()
    var text: String
    var kind: Kind
    var source: String   // "From your chat, Mon 23"
}

struct CrisisService: Identifiable, Hashable {
    let id = UUID()
    let country: String       // ISO code
    let countryName: String
    let name: String
    let call: String?
    let text: String?
    let chatURL: URL?
    let emergency: String
}

enum Fixtures {
    static let calendar = Calendar(identifier: .gregorian)
    static func day(_ offset: Int, hour: Int = 14) -> Date {
        calendar.date(bySettingHour: hour, minute: 0, second: 0, of: calendar.date(byAdding: .day, value: offset, to: .now)!)!
    }

    static let memories: [Memory] = [
        Memory(text: "Final interview at Northwind", kind: .plan(date: day(2), followup: .scheduled(day(2, hour: 19))), source: "From your chat, Mon 23"),
        Memory(text: "Mia's birthday dinner", kind: .plan(date: day(5, hour: 20), followup: .scheduled(day(6, hour: 10))), source: "From your chat, Sun 22"),
        Memory(text: "Dentist", kind: .plan(date: day(9, hour: 9), followup: .followupsOff), source: "From your chat, Sat 21"),
        Memory(text: "Dana — the team lead you liked", kind: .person, source: "From your chat, Mon 23"),
        Memory(text: "Mia, your sister", kind: .person, source: "From your chat, Sun 22"),
        Memory(text: "Loves oat flat whites", kind: .like, source: "From your chat, Fri 20"),
        Memory(text: "Learning Japanese, about N4 level", kind: .life, source: "From your chat, Thu 19"),
    ]

    /// Bundled offline list (mvp-spec §18.5). Verify every number before release.
    static let crisisServices: [CrisisService] = [
        CrisisService(country: "US", countryName: "United States", name: "988 Suicide & Crisis Lifeline", call: "988", text: "988", chatURL: URL(string: "https://988lifeline.org/chat"), emergency: "911"),
        CrisisService(country: "CA", countryName: "Canada", name: "9-8-8 Suicide Crisis Helpline", call: "988", text: "988", chatURL: nil, emergency: "911"),
        CrisisService(country: "GB", countryName: "United Kingdom", name: "Samaritans", call: "116 123", text: nil, chatURL: nil, emergency: "999"),
        CrisisService(country: "AU", countryName: "Australia", name: "Lifeline", call: "13 11 14", text: "0477 13 11 14", chatURL: URL(string: "https://www.lifeline.org.au/crisis-chat/"), emergency: "000"),
    ]
}
