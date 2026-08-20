import MWDATCore
import SwiftUI

struct MainAppView: View {
    var wearables: WearablesInterface
    var viewModel: WearablesViewModel

    var body: some View {
        if viewModel.registrationState == .registered {
            VStack(spacing: 20) {
                Image(systemName: "glasses")
                    .font(.system(size: 60))
                Text("Connected to Glasses")
                    .font(.title2)
                Text("\(viewModel.devices.count) device(s) found")
                    .foregroundStyle(.secondary)
                Button("Disconnect") {
                    viewModel.disconnectGlasses()
                }
                .buttonStyle(.borderedProminent)
            }
        } else {
            HomeScreenView(viewModel: viewModel)
        }
    }
}
