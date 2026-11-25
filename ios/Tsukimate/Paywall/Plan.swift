import Foundation

/// One subscription plan as StoreKit would give it (localized price, currency, period).
/// shortcut: fixed USD prices; read `Product.displayPrice` / `priceFormatStyle` from StoreKit 2 when products exist.
struct Plan: Identifiable, Hashable, Sendable {
    enum Period: Sendable { case month, year }

    let id: String
    let period: Period
    let price: Decimal
    let currencyCode: String

    static let monthly = Plan(id: "app.tsukimate.premium.monthly", period: .month, price: Decimal(string: "9.99")!, currencyCode: "USD")
    static let yearly = Plan(id: "app.tsukimate.premium.yearly", period: .year, price: Decimal(string: "79.99")!, currencyCode: "USD")

    var name: String { period == .year ? "Yearly" : "Monthly" }
    var unit: String { period == .year ? "year" : "month" }

    /// Price per month, rounded to cents (yearly / 12).
    var monthlyEquivalent: Decimal {
        var raw = period == .year ? price / 12 : price
        var out = Decimal()
        NSDecimalRound(&out, &raw, 2, .plain)
        return out
    }

    /// Whole-percent saving against paying `monthly` for the same time. Rounded down so the claim is never overstated.
    func savingPercent(against monthly: Plan) -> Int {
        guard period == .year else { return 0 }
        let full = monthly.price * 12
        guard full > 0 else { return 0 }
        var raw = (full - price) / full * 100
        var out = Decimal()
        NSDecimalRound(&out, &raw, 0, .down)
        return max(0, NSDecimalNumber(decimal: out).intValue)
    }

    func format(_ amount: Decimal, locale: Locale = .current) -> String {
        amount.formatted(.currency(code: currencyCode).locale(locale))
    }

    var priceText: String { format(price) }
    var monthlyEquivalentText: String { format(monthlyEquivalent) }

    /// "$79.99/year". One localizable key per period, so translators can reorder it.
    var pricePerPeriod: String {
        period == .year ? String(localized: "\(priceText)/year") : String(localized: "\(priceText)/month")
    }
    /// "per year" under the price on a plan card.
    var perPeriod: String { period == .year ? String(localized: "per year") : String(localized: "per month") }

    func renewalDate(from start: Date = .now) -> Date {
        Calendar.current.date(byAdding: period == .year ? .year : .month, value: 1, to: start) ?? start
    }
}
