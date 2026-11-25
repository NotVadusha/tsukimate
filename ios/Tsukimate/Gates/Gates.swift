import SwiftUI

// STUBS — owned by the paywall/gates agent. Keep these type names and initializers.
struct AdultsOnlyGate: View { var body: some View { Text("Adults only") } }
struct BasicModeExplainer: View { var body: some View { Text("Basic mode") } }
struct CantConnectGate: View { var onRetry: () -> Void = {}; var body: some View { Text("Can't connect") } }
struct NoFreeDaysGate: View { var body: some View { Text("No free days") } }
struct CrisisResourcesView: View { var body: some View { Text("Help now") } }
