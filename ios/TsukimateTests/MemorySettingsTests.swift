import Testing
import Foundation
@testable import Tsukimate

@Suite("Memory and settings")
@MainActor
struct MemorySettingsTests {
    var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }
    let us = Locale(identifier: "en_US")
    func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour, minute: minute))!   // Nov 26 2026 is a Thursday
    }

    @Test func followupTextPerStatus() {
        // Foundation puts a narrow no-break space before "PM"; compare with plain spaces.
        func plain(_ s: String?) -> String? { s?.replacingOccurrences(of: "\u{202F}", with: " ") }
        #expect(plain(MemoryText.followup(.scheduled(date(26, 19)), calendar: cal, locale: us)) == "Yuki will message Thu 7 PM")
        #expect(plain(MemoryText.followup(.scheduled(date(26, 19, 30)), calendar: cal, locale: us)) == "Yuki will message Thu 7:30 PM")
        #expect(MemoryText.when(date(26, 19), calendar: cal, locale: Locale(identifier: "en_GB")) == "Thu 19:00")
        #expect(MemoryText.followup(.notificationsOff) == "Notifications off")
        #expect(MemoryText.followup(.needsPremium) == "Needs Premium")
        #expect(MemoryText.followup(.followupsOff) == "Follow-ups off")
        #expect(MemoryText.followup(.none) == nil)
    }

    @Test func followupTimeSameEveningOrNextMorning() {
        #expect(MemoryText.followupTime(after: date(26, 14), calendar: cal) == date(26, 19))
        #expect(MemoryText.followupTime(after: date(26, 9), calendar: cal) == date(26, 19))
        #expect(MemoryText.followupTime(after: date(26, 20), calendar: cal) == date(27, 10))
    }

    @Test func groupsPlansByDateThenFacts() {
        let later = Memory(text: "Later", kind: .plan(date: date(28, 9), followup: .none), source: "")
        let sooner = Memory(text: "Sooner", kind: .plan(date: date(26, 9), followup: .none), source: "")
        let person = Memory(text: "Mia", kind: .person, source: "")
        let like = Memory(text: "Tea", kind: .like, source: "")
        let s = MemoryText.sections([person, later, like, sooner])
        #expect(s.upcoming.map(\.text) == ["Sooner", "Later"])
        #expect(s.aboutYou.map(\.text) == ["Mia", "Tea"])
    }

    @Test func forgetSaysFollowupGoesToo() {
        let planned = Memory(text: "A", kind: .plan(date: date(26, 9), followup: .scheduled(date(26, 19))), source: "")
        let quiet = Memory(text: "B", kind: .plan(date: date(26, 9), followup: .followupsOff), source: "")
        #expect(MemoryText.forgetMessage(planned).contains("won't message you about it"))
        #expect(!MemoryText.forgetMessage(quiet).contains("message you"))
    }

    @Test func priceUsesLocaleCurrency() {
        #expect(Price.fromMonthly == " from \(Decimal(string: "9.99")!.formatted(.currency(code: Price.currencyCode))) a month")
    }

    @Test func membershipHeaderCopy() {
        #expect(MembershipHeader(membership: .freeDays(left: 9)).title == "Free days · 9 left")
        #expect(MembershipHeader(membership: .billingRetry).title == "Billing problem")
    }

    @Test func everyCatalogIdRenders() {
        let ids = Set((MemoryCatalog.entries + SettingsCatalog.entries).map(\.id))
        for id in ["M1", "M1-empty", "M1-loading", "M1-failed", "M1-basic", "M2", "M2-forget",
                   "S1", "S1-premium", "S1-billing", "S2", "S2-cancelled", "S2-restoring", "S3", "S3-denied",
                   "S4", "S5", "S6", "S7", "S7-failed"] {
            #expect(ids.contains(id), "missing \(id)")
        }
    }
}
