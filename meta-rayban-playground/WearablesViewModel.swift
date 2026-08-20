import MWDATCore
import Observation
import SwiftUI

@Observable
@MainActor
class WearablesViewModel {
    var devices: [DeviceIdentifier]
    var registrationState: RegistrationState
    var showGettingStartedSheet = false
    var showError = false
    var errorMessage = ""
    var requiresFirmwareUpdate = false

    @ObservationIgnored private var registrationTask: Task<Void, Never>?
    @ObservationIgnored private var deviceStreamTask: Task<Void, Never>?
    @ObservationIgnored private var setupDeviceStreamTask: Task<Void, Never>?
    private let wearables: WearablesInterface
    private var deviceCompatibility: [DeviceIdentifier: Compatibility] = [:]
    private var compatibilityListenerTokens: [DeviceIdentifier: AnyListenerToken] = [:]

    init() {
        self.wearables = Wearables.shared
        self.devices = wearables.devices
        self.registrationState = wearables.registrationState

        setupDeviceStreamTask = Task {
            await setupDeviceStream()
        }

        registrationTask = Task {
            for await state in wearables.registrationStateStream() {
                let prev = self.registrationState
                self.registrationState = state
                if !showGettingStartedSheet, state == .registered, prev == .registering {
                    showGettingStartedSheet = true
                }
            }
        }
    }

    isolated deinit {
        registrationTask?.cancel()
        deviceStreamTask?.cancel()
        setupDeviceStreamTask?.cancel()
    }

    private func setupDeviceStream() async {
        if let task = deviceStreamTask, !task.isCancelled {
            task.cancel()
        }
        deviceStreamTask = Task {
            for await devices in wearables.devicesStream() {
                self.devices = devices
                monitorDeviceCompatibility(devices: devices)
            }
        }
    }

    private func monitorDeviceCompatibility(devices: [DeviceIdentifier]) {
        let deviceSet = Set(devices)
        compatibilityListenerTokens = compatibilityListenerTokens.filter { deviceSet.contains($0.key) }
        deviceCompatibility = deviceCompatibility.filter { deviceSet.contains($0.key) }
        updateFirmwareUpdateRequired()

        for deviceId in devices {
            guard compatibilityListenerTokens[deviceId] == nil else { continue }
            guard let device = wearables.deviceForIdentifier(deviceId) else { continue }
            deviceCompatibility[deviceId] = device.compatibility()
            updateFirmwareUpdateRequired()

            let deviceName = device.nameOrId()
            let token = device.addCompatibilityListener { [weak self] compatibility in
                Task { [weak self] in
                    await self?.handleCompatibilityChange(compatibility, deviceId: deviceId, deviceName: deviceName)
                }
            }
            compatibilityListenerTokens[deviceId] = token
        }
    }

    func connectGlasses() {
        guard registrationState != .registering else { return }
        Task { @MainActor in
            do {
                try await wearables.startRegistration()
            } catch let error as RegistrationError {
                showError(error.description)
            } catch {
                showError(error.localizedDescription)
            }
        }
    }

    func disconnectGlasses() {
        Task { @MainActor in
            do {
                try await wearables.startUnregistration()
            } catch let error as UnregistrationError {
                showError(error.description)
            } catch {
                showError(error.localizedDescription)
            }
        }
    }

    func showError(_ error: String) {
        errorMessage = error
        showError = true
    }

    func dismissError() {
        showError = false
    }

    private func updateFirmwareUpdateRequired() {
        requiresFirmwareUpdate = deviceCompatibility.values.contains(.deviceUpdateRequired)
    }

    private func handleCompatibilityChange(_ compatibility: Compatibility, deviceId: DeviceIdentifier, deviceName: String) {
        deviceCompatibility[deviceId] = compatibility
        updateFirmwareUpdateRequired()
        if compatibility == .deviceUpdateRequired {
            showError("Device '\(deviceName)' requires an update to work with this app")
        }
    }
}
