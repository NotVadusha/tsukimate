import Foundation
import Observation

/// P2 states (design/app-screens.md §7).
enum PurchaseState: Equatable, Sendable {
    case idle, purchasing, waitingForApproval, activating, activationFailed, cancelled, done
    case restoring, nothingToRestore, restored

    /// Cancelled just closes the status screen, so only these states show P2.
    var showsStatus: Bool { self != .idle && self != .cancelled }
}

/// Local stand-in for StoreKit 2 (`Product.purchase()`, `AppStore.sync()`) plus the `/v1/billing/sync` call.
/// shortcut: scripted results and no network; replace with StoreKit and the worker when they exist.
struct FakePurchaseService: Sendable {
    enum StoreResult: Sendable { case purchased, pending, userCancelled }
    var storeResult: StoreResult = .purchased
    /// Whether this Apple Account has a subscription that Restore can find.
    var hasPurchaseToRestore = false
    /// Number of sync calls that fail before one succeeds.
    var syncFailures = 0
    var delay: Duration = .seconds(1.2)
}

@MainActor @Observable
final class PurchaseFlow {
    private(set) var state: PurchaseState = .idle
    private let service: FakePurchaseService
    private let sleep: @Sendable (Duration) async -> Void
    private var syncAttempts = 0
    private var busy: Bool { [.purchasing, .activating, .restoring].contains(state) }

    init(service: FakePurchaseService = .init(),
         sleep: @escaping @Sendable (Duration) async -> Void = { try? await Task.sleep(for: $0) }) {
        self.service = service
        self.sleep = sleep
    }

    func buy(_ plan: Plan) async {
        guard state == .idle || state == .cancelled else { return }
        state = .purchasing
        await sleep(service.delay)
        switch service.storeResult {
        case .userCancelled: state = .cancelled
        case .pending: state = .waitingForApproval
        case .purchased: await activate()
        }
    }

    /// Syncs the entitlement with the server after a purchase, or as Retry activation. It never charges again.
    func activate() async {
        guard !busy || state == .purchasing else { return }
        state = .activating
        await sleep(service.delay)
        state = sync() ? .done : .activationFailed
    }

    /// Restore purchases: looks for a transaction first, then syncs it. Says so plainly when there is nothing.
    func restore() async {
        guard !busy else { return }
        state = .restoring
        await sleep(service.delay)
        guard service.hasPurchaseToRestore else { state = .nothingToRestore; return }
        await sleep(service.delay)
        state = sync() ? .restored : .activationFailed
    }

    func reset() { state = .idle }

    private func sync() -> Bool {
        syncAttempts += 1
        return syncAttempts > service.syncFailures
    }
}
