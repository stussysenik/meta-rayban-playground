#if DEBUG

import MWDATMockDevice
import SwiftUI

struct MockDeviceCardView: View {
  @Bindable var viewModel: ViewModel
  let onUnpairDevice: () -> Void

  @State private var showingVideoPicker = false
  @State private var showingImagePicker = false
  @State private var expanded = true

  private var isCameraSourceSelected: Bool {
    viewModel.cameraSource == .front || viewModel.cameraSource == .back
  }

  var body: some View {
    CardView {
      VStack(spacing: 0) {
        HStack {
          VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.deviceName)
              .font(.headline)
              .fontWeight(.semibold)
              .foregroundStyle(.primary)
              .lineLimit(1)
              .truncationMode(.tail)
            Text(viewModel.id)
              .font(.caption)
              .foregroundStyle(.secondary)
              .lineLimit(1)
              .truncationMode(.middle)
          }

          Spacer()

          MockDeviceKitButton("Unpair", style: .destructive, expandsHorizontally: false) {
            onUnpairDevice()
          }
        }
        .contentShape(Rectangle())
        .onTapGesture {
          withAnimation {
            expanded.toggle()
          }
        }

        if expanded {
          Divider()
            .padding(.vertical, 4)

          VStack(spacing: 8) {
            VStack(spacing: 0) {
              Toggle(
                "Power",
                isOn: Binding(
                  get: { viewModel.isPoweredOn },
                  set: { newValue in
                    if newValue { viewModel.powerOn() } else { viewModel.powerOff() }
                  }
                )
              )
              .frame(height: 36)

              Toggle(
                "Donned",
                isOn: Binding(
                  get: { viewModel.isDonned },
                  set: { newValue in
                    if newValue { viewModel.don() } else { viewModel.doff() }
                  }
                )
              )
              .frame(height: 36)

              Toggle(
                "Unfolded",
                isOn: Binding(
                  get: { viewModel.isUnfolded },
                  set: { newValue in
                    if newValue { viewModel.unfold() } else { viewModel.fold() }
                  }
                )
              )
              .frame(height: 36)
            }

            Text("Capacitive Touch Events")
              .font(.subheadline)
              .fontWeight(.medium)
              .foregroundStyle(.secondary)
              .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
              MockDeviceKitButton("Tap") {
                viewModel.captouchTap()
              }
              MockDeviceKitButton("Tap & Hold") {
                viewModel.captouchTapAndHold()
              }
            }

            CameraSourcePicker(
              cameraSource: viewModel.cameraSource,
              hasCameraFeed: viewModel.hasCameraFeed,
              onFrontCamera: { viewModel.setCameraFeed(.front) },
              onBackCamera: { viewModel.setCameraFeed(.back) },
              onVideoFile: { showingVideoPicker = true }
            )
            .sheet(isPresented: $showingVideoPicker) {
              MediaPickerView(mode: .video) { url, _ in
                viewModel.selectVideo(from: url)
              }
            }

            if !isCameraSourceSelected {
              if viewModel.hasCapturedImage {
                Text("Has captured image")
                  .font(.caption)
                  .foregroundStyle(.green)
                  .frame(maxWidth: .infinity, alignment: .leading)
              }

              MockDeviceKitButton("Select image") {
                showingImagePicker = true
              }
              .sheet(isPresented: $showingImagePicker) {
                MediaPickerView(mode: .image) { url, _ in
                  viewModel.selectImage(from: url)
                }
              }
            }
          }
        }
      }
      .padding()
    }
    .alert("Camera Access Required", isPresented: $viewModel.showCameraPermissionAlert) {
      Button("Open Settings") {
        viewModel.openSettings()
      }
      Button("Cancel", role: .cancel) {}
    } message: {
      Text("Camera access was denied. Please enable it in Settings to use the camera source.")
    }
  }
}

private struct CameraSourcePicker: View {
  let cameraSource: CameraFacing?
  let hasCameraFeed: Bool
  let onFrontCamera: () -> Void
  let onBackCamera: () -> Void
  let onVideoFile: () -> Void

  private var currentSourceLabel: String {
    if let source = cameraSource {
      return source == .front ? "Front Camera" : "Back Camera"
    } else if hasCameraFeed {
      return "Video File"
    }
    return "None"
  }

  var body: some View {
    Menu {
      Button("Front Camera") { onFrontCamera() }
      Button("Back Camera") { onBackCamera() }
      Button("Video File") { onVideoFile() }
    } label: {
      HStack {
        Text("Camera Source: \(currentSourceLabel)")
          .font(.body)
          .foregroundStyle(.primary)
        Spacer()
        Image(systemName: "chevron.down")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      .frame(maxWidth: .infinity, minHeight: 44)
      .padding(.horizontal, 12)
      .overlay(
        RoundedRectangle(cornerRadius: 16)
          .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
      )
    }
  }
}

#endif
