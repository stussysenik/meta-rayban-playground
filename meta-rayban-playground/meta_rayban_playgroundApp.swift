import SwiftUI
import MWDATCore

#if DEBUG
import MWDATMockDevice
#endif

@main
struct meta_rayban_playgroundApp: App {
    @State private var wearablesViewModel = WearablesViewModel()
    #if DEBUG
    @State private var debugMenuViewModel = DebugMenuViewModel(mockDeviceKit: MockDeviceKit.shared)
    #endif

    init() {
        do {
            try Wearables.configure()
        } catch {
            NSLog("[meta-rayban-playground] Failed to configure Wearables SDK: \(error)")
        }

        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--ui-testing") {
            MockDeviceKit.shared.enable(config: MockDeviceKitConfig(initiallyRegistered: false))
            let portFilePath = ProcessInfo.processInfo.environment["MWDAT_TEST_SERVER_PORT_FILE"]
            Task {
                try await MockDeviceKit.shared.startTestServer(portFilePath: portFilePath)
            }
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            MainAppView(wearables: Wearables.shared, viewModel: wearablesViewModel)
                .alert("Error", isPresented: $wearablesViewModel.showError) {
                    Button("OK") {
                        wearablesViewModel.dismissError()
                    }
                } message: {
                    Text(wearablesViewModel.errorMessage)
                }
            #if DEBUG
                .sheet(isPresented: $debugMenuViewModel.showDebugMenu) {
                    MockDeviceKitView(viewModel: debugMenuViewModel.mockDeviceKitViewModel)
                }
                .overlay {
                    DebugMenuView(debugMenuViewModel: debugMenuViewModel)
                }
            #endif
            RegistrationView(viewModel: wearablesViewModel)
        }
    }
}
