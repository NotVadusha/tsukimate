import SwiftUI

enum PaywallContext: Hashable { case settings, freeDaysOver, dailyLimit }

// STUB — owned by the paywall/gates agent. Keep these type names and initializers.
struct PaywallView: View {
    var context: PaywallContext
    var body: some View { Text("Premium") }
}
