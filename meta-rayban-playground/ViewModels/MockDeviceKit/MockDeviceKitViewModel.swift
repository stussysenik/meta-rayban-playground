#if DEBUG

import Foundation
import MWDATMockDevice
import Observation

extension MockDeviceKitView {
  @Observable
  @MainActor
  class ViewModel {
    private let mockDeviceKit: MockDeviceKitInterface
    var cardViewModels: [MockDeviceCardView.ViewModel] = []
    var isEnabled: Bool

    init(mockDeviceKit: MockDeviceKitInterface) {
      self.mockDeviceKit = mockDeviceKit
      self.isEnabled = mockDeviceKit.isEnabled
      self.cardViewModels = mockDeviceKit.pairedDevices.map { MockDeviceCardView.ViewModel(device: $0) }
    }

    func enable() {
      mockDeviceKit.enable()
      isEnabled = true
    }

    func disable() {
      mockDeviceKit.disable()
      cardViewModels = []
      isEnabled = false
    }

    func pairRaybanMeta() {
      let mockDevice = mockDeviceKit.pairRaybanMeta()
      cardViewModels.append(MockDeviceCardView.ViewModel(device: mockDevice))
    }

    func unpairDevice(_ device: MockDevice) {
      if let idx = cardViewModels.firstIndex(where: { $0.id == device.deviceIdentifier }) {
        cardViewModels.remove(at: idx)
        mockDeviceKit.unpairDevice(device)
      }
    }
  }
}

#endif
