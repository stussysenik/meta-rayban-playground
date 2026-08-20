#if DEBUG

import AVFoundation
import Foundation
import MWDATMockDevice
import Observation
import UIKit

extension MockDeviceCardView {
  @Observable
  @MainActor
  final class ViewModel {
    let device: MockDevice
    var hasCameraFeed: Bool = false
    var hasCapturedImage: Bool = false
    var cameraSource: CameraFacing?
    var isPoweredOn: Bool = false
    var isDonned: Bool = false
    var isUnfolded: Bool = false
    var showCameraPermissionAlert: Bool = false

    init(device: MockDevice, hasCameraFeed: Bool = false, hasCapturedImage: Bool = false) {
      self.device = device
      self.hasCameraFeed = hasCameraFeed
      self.hasCapturedImage = hasCapturedImage
    }

    var id: String { device.deviceIdentifier }

    var deviceName: String {
      return "RayBan Meta Glasses"
    }

    func powerOn() {
      device.powerOn()
      isPoweredOn = true
    }

    func powerOff() {
      device.powerOff()
      isPoweredOn = false
      isDonned = false
      isUnfolded = false
    }

    func don() {
      device.don()
      isDonned = true
      isUnfolded = true
    }

    func doff() {
      device.doff()
      isDonned = false
    }

    func unfold() {
      if let rayBanDevice = device as? MockDisplaylessGlasses {
        rayBanDevice.unfold()
        isUnfolded = true
      }
    }

    func fold() {
      if let rayBanDevice = device as? MockDisplaylessGlasses {
        rayBanDevice.fold()
        isUnfolded = false
        isDonned = false
      }
    }

    func captouchTap() {
      (device as? MockDisplaylessGlasses)?.services.captouch.tap()
    }

    func captouchTapAndHold() {
      (device as? MockDisplaylessGlasses)?.services.captouch.tapAndHold()
    }

    func setCameraFeed(_ facing: CameraFacing) {
      if let cameraKit = (device as? MockDisplaylessGlasses)?.services.camera {
        Task {
          let status = AVCaptureDevice.authorizationStatus(for: .video)
          if status == .denied || status == .restricted {
            self.showCameraPermissionAlert = true
            return
          }
          let granted = await AVCaptureDevice.requestAccess(for: .video)
          guard granted else {
            self.showCameraPermissionAlert = true
            return
          }
          await cameraKit.setCameraFeed(cameraFacing: facing)
          self.cameraSource = facing
          self.hasCameraFeed = false
        }
      }
    }

    func openSettings() {
      if let url = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(url)
      }
    }

    func selectVideo(from url: URL) {
      if let cameraKit = (device as? MockDisplaylessGlasses)?.services.camera {
        cameraKit.setCameraFeed(fileURL: url)
        hasCameraFeed = true
        cameraSource = nil
      }
    }

    func selectImage(from url: URL) {
      if let cameraKit = (device as? MockDisplaylessGlasses)?.services.camera {
        cameraKit.setCapturedImage(fileURL: url)
        hasCapturedImage = true
      }
    }
  }
}

#endif
