import FinderSync
import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "terminal")
                .font(.system(size: 48, weight: .regular))
                .foregroundStyle(.secondary)

            Text("FinderUtil")
                .font(.title2.bold())

            Text("Enable the extension, then add its terminal icon to the Finder toolbar.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Manage Finder Extensions") {
                FIFinderSyncController.showExtensionManagementInterface()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(30)
        .frame(width: 420)
    }
}
