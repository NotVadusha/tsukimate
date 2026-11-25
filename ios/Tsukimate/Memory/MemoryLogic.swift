import Foundation
import SwiftUI

/// Pure text and grouping rules for M1/M2, kept out of the views so tests can pin them.
enum MemoryText {
    /// "Thu 7 PM" ("Thu 7:30 PM" off the hour); 24-hour locales always get minutes: "Thu 19:00".
    static func when(_ date: Date, calendar: Calendar = .current, locale: Locale = .current) -> String {
        var style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
            .weekday(.abbreviated).hour(.defaultDigits(amPM: .abbreviated))
        let twelveHour = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: locale)?.contains("a") ?? false
        if !twelveHour || calendar.component(.minute, from: date) != 0 { style = style.minute() }
        return date.formatted(style).replacingOccurrences(of: ", ", with: " ")
    }

    /// Follow-up status line from the server status (spec §5 M1).
    static func followup(_ status: Memory.FollowupStatus, calendar: Calendar = .current, locale: Locale = .current) -> String? {
        switch status {
        case .scheduled(let date): "Yuki will message \(when(date, calendar: calendar, locale: locale))"
        case .notificationsOff: "Notifications off"
        case .needsPremium: "Needs Premium"
        case .followupsOff: "Follow-ups off"
        case .none: nil
        }
    }

    /// Forget confirmation: says that a scheduled follow-up goes too.
    static func forgetMessage(_ m: Memory) -> String {
        if case .scheduled = m.followup { return "Yuki won't use this in future replies, and won't message you about it." }
        return "Yuki won't use this in future replies."
    }

    /// When Yuki follows up on a plan: the same evening for daytime plans, the next morning for evening ones.
    /// shortcut: mirrors the fixture rule; the server owns the real schedule (quiet hours, 2-a-day cap).
    static func followupTime(after plan: Date, calendar: Calendar = .current) -> Date {
        let hour = calendar.component(.hour, from: plan)
        let day = hour < 17 ? plan : calendar.date(byAdding: .day, value: 1, to: plan)!
        return calendar.date(bySettingHour: hour < 17 ? 19 : 10, minute: 0, second: 0, of: day)!
    }

    /// M1 sections: plans by date first, then everything else in saved order.
    static func sections(_ memories: [Memory]) -> (upcoming: [Memory], aboutYou: [Memory]) {
        var upcoming: [(Date, Memory)] = [], about: [Memory] = []
        for m in memories {
            if case .plan(let date, _) = m.kind { upcoming.append((date, m)) } else { about.append(m) }
        }
        return (upcoming.sorted { $0.0 < $1.0 }.map(\.1), about)
    }
}

extension MemoryText {
    struct Group { let title: String; let icon: String; let tint: Color; let items: [Memory] }
    /// "About you" split by area of life (People, Likes, Life), empty groups dropped.
    static func groups(_ about: [Memory]) -> [Group] {
        let people = about.filter { $0.kind == .person }
        let likes = about.filter { $0.kind == .like }
        let life = about.filter { $0.kind == .life }
        return [Group(title: "People", icon: "person.2.fill", tint: Color(red: 0.93, green: 0.42, blue: 0.62), items: people),
                Group(title: "Likes", icon: "heart.fill", tint: Color(red: 0.92, green: 0.45, blue: 0.4), items: likes),
                Group(title: "Life", icon: "leaf.fill", tint: Color(red: 0.2, green: 0.68, blue: 0.66), items: life)]
            .filter { !$0.items.isEmpty }
    }
}

extension Memory {
    var planDate: Date? { if case .plan(let d, _) = kind { d } else { nil } }
    var followup: FollowupStatus { if case .plan(_, let f) = kind { f } else { .none } }

    var icon: (name: String, label: String) {
        switch kind {
        case .plan: ("calendar", "Plan")
        case .person: ("person.fill", "Person")
        case .like: ("heart.fill", "Likes")
        case .life: ("leaf.fill", "Life")
        }
    }
}
