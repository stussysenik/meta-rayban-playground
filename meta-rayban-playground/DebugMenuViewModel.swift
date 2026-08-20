#if DEBUG

import MWDATMockDevice
import Observation
import SwiftUI

@Observable
@MainActor
class DebugMenuViewModel {
    public var showDebugMenu: Bool
    public var mockDeviceKitViewModel: MockDeviceKitView.ViewModel

    init(mockDeviceKit: MockDeviceKitInterface) {
        self.mockDeviceKitViewModel = MockDeviceKitView.ViewModel(mockDeviceKit: mockDeviceKit)
        self.showDebugMenu = false
    }
}

#endif
