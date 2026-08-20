import MWDATCore
import SwiftUI

struct HomeScreenView: View {
    var viewModel: WearablesViewModel

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "glasses")
                .font(.system(size: 80))
                .foregroundStyle(.blue)

            VStack(spacing: 8) {
                Text("Meta Ray-Ban Playground")
                    .font(.title)
                    .fontWeight(.bold)

                Text("Connect your Ray-Ban Meta smart glasses to get started.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()

            VStack(spacing: 12) {
                Text("You'll be redirected to the Meta AI app to confirm your connection.")
                    .font(.caption)
                    .foregroundStyle(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                Button {
                    viewModel.connectGlasses()
                } label: {
                    HStack {
                        if viewModel.registrationState == .registering {
                            ProgressView()
                                .tint(.white)
                        }
                        Text(viewModel.registrationState == .registering ? "Connecting..." : "Connect My Glasses")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.registrationState == .registering ? Color.gray : Color.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(viewModel.registrationState == .registering)
                .padding(.horizontal, 24)
            }

            Spacer()
        }
    }
}
