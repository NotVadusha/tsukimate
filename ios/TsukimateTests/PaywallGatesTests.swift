import Testing
import Foundation
@testable import Tsukimate

@Suite("Paywall pricing")
struct PricingTests {
    let us = Locale(identifier: "en_US")

    @Test func yearlyMonthlyEquivalentRoundsToCents() {
        #expect(Plan.yearly.monthlyEquivalent == Decimal(string: "6.67")!)
        #expect(Plan.yearly.format(Plan.yearly.monthlyEquivalent, locale: us) == "$6.67")
        #expect(Plan.monthly.monthlyEquivalent == Plan.monthly.price)
    }

    @Test func savingIsRoundedDown() {
        // 1 - 79.99 / 119.88 = 33.27 %
        #expect(Plan.yearly.savingPercent(against: .monthly) == 33)
        #expect(Plan.monthly.savingPercent(against: .monthly) == 0)
        let cheap = Plan(id: "x", period: .year, price: Decimal(string: "119.87")!, currencyCode: "USD")
        #expect(cheap.savingPercent(against: .monthly) == 0)   // 0.008 % rounds down, never up
        let pricey = Plan(id: "y", period: .year, price: 200, currencyCode: "USD")
        #expect(pricey.savingPercent(against: .monthly) == 0)  // never a negative saving
    }

    @Test func priceText() {
        #expect(Plan.yearly.format(Plan.yearly.price, locale: us) == "$79.99")
        #expect(Plan.monthly.format(Plan.monthly.price, locale: us) == "$9.99")
    }
}

@Suite("Purchase flow")
@MainActor
struct PurchaseFlowTests {
    let noSleep: @Sendable (Duration) async -> Void = { _ in await Task.yield() }

    @Test func successGoesToDone() async {
        let flow = PurchaseFlow(service: .init(storeResult: .purchased), sleep: noSleep)
        #expect(flow.state == .idle)
        await flow.buy(.yearly)
        #expect(flow.state == .done)
    }

    @Test func passesThroughPurchasingAndActivating() async {
        let seen = Recorder()
        let flow = PurchaseFlow(service: .init(storeResult: .purchased), sleep: { _ in await seen.mark() })
        seen.flow = flow
        await flow.buy(.monthly)
        #expect(seen.states == [.purchasing, .activating])
        #expect(flow.state == .done)
    }

    @Test func cancelledDoesNotShowStatus() async {
        let flow = PurchaseFlow(service: .init(storeResult: .userCancelled), sleep: noSleep)
        await flow.buy(.yearly)
        #expect(flow.state == .cancelled)
        #expect(!flow.state.showsStatus)
    }

    @Test func askToBuyWaitsForApproval() async {
        let flow = PurchaseFlow(service: .init(storeResult: .pending), sleep: noSleep)
        await flow.buy(.yearly)
        #expect(flow.state == .waitingForApproval)
        #expect(flow.state.showsStatus)
    }

    @Test func failedActivationRetriesWithoutRepurchase() async {
        let flow = PurchaseFlow(service: .init(storeResult: .purchased, syncFailures: 1), sleep: noSleep)
        await flow.buy(.yearly)
        #expect(flow.state == .activationFailed)
        await flow.buy(.yearly)                      // a second buy is ignored while a purchase is pending
        #expect(flow.state == .activationFailed)
        await flow.activate()
        #expect(flow.state == .done)
    }

    @Test func restoreWithNothingSaysSo() async {
        let flow = PurchaseFlow(service: .init(hasPurchaseToRestore: false), sleep: noSleep)
        await flow.restore()
        #expect(flow.state == .nothingToRestore)
        #expect(flow.state.showsStatus)
    }

    @Test func restoreFindsPurchase() async {
        let seen = Recorder()
        let flow = PurchaseFlow(service: .init(hasPurchaseToRestore: true), sleep: { _ in await seen.mark() })
        seen.flow = flow
        await flow.restore()
        #expect(seen.states == [.restoring, .restoring])   // never shows the "payment went through" activating copy
        #expect(flow.state == .restored)
    }

    @Test func restoreSyncFailureCanRetry() async {
        let flow = PurchaseFlow(service: .init(hasPurchaseToRestore: true, syncFailures: 1), sleep: noSleep)
        await flow.restore()
        #expect(flow.state == .activationFailed)
        await flow.activate()
        #expect(flow.state == .done)
    }

    @Test func resetReturnsToIdle() async {
        let flow = PurchaseFlow(service: .init(storeResult: .pending), sleep: noSleep)
        await flow.buy(.yearly)
        flow.reset()
        #expect(flow.state == .idle)
    }
}

@MainActor
private final class Recorder {
    weak var flow: PurchaseFlow?
    var states: [PurchaseState] = []
    nonisolated func mark() async { await MainActor.run { if let s = flow?.state { states.append(s) } } }
}
