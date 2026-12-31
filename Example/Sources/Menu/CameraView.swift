import Mavsdk
import SwiftUI

struct CameraView: View {
    let drone: System
    @State private var camera: Camera.Information?

    var body: some View {
        List {
            if let camera {
                CameraSections(drone: drone, camera: camera)
            } else {
                InfoRow(title: "Camera", value: "No camera found")
            }
        }
        .navigationTitle("Camera")
        .task {
            for await list in drone.camera.cameraList { camera = list.cameras.first }
        }
    }
}

private struct CameraSections: View {
    let drone: System
    let camera: Camera.Information
    private var id: Int32 { camera.componentId }

    var body: some View {
        Section("Status") {
            InfoRow(title: "Camera", value: "\(camera.vendorName) \(camera.modelName)")
            LiveRow("Mode", drone.camera.mode) { "\($0.mode)" }
            LiveRow("Last photo", drone.camera.captureInfo) { "#\($0.index)\n\($0.fileUrl)" }
            LiveRow("Storage", drone.camera.storage) {
                String(
                    format: "%.0f of %.0f MiB used",
                    $0.storage.usedStorageMib, $0.storage.totalStorageMib)
            }
        }
        Section("Settings") {
            NavigationLink("Camera settings") { CameraSettingsView(drone: drone, cameraID: id) }
        }
        Section("Actions") {
            RequestButton("Photo mode") {
                try await drone.camera.setMode(componentId: id, mode: .photo)
            }
            RequestButton("Video mode") {
                try await drone.camera.setMode(componentId: id, mode: .video)
            }
            RequestButton("Take photo") { try await drone.camera.takePhoto(componentId: id) }
            RequestButton("Take a photo every 2 s") {
                try await drone.camera.startPhotoInterval(componentId: id, intervalS: 2)
            }
            RequestButton("Stop taking photos") {
                try await drone.camera.stopPhotoInterval(componentId: id)
            }
            RequestButton("Start recording") { try await drone.camera.startVideo(componentId: id) }
            RequestButton("Stop recording") { try await drone.camera.stopVideo(componentId: id) }
            RequestButton("Format storage") {
                try await drone.camera.formatStorage(componentId: id, storageId: 1)
            }
        }
    }
}

struct CameraSettingsView: View {
    let drone: System
    let cameraID: Int32
    @State private var settings: [Camera.Setting] = []
    @State private var possible: [Camera.SettingOptions] = []

    var body: some View {
        List(settings, id: \.settingId) { setting in
            LabeledContent(setting.settingDescription) {
                Menu(setting.option.optionDescription) {
                    ForEach(options(for: setting), id: \.optionId) { option in
                        Button(option.optionDescription) { set(setting, to: option) }
                    }
                }
            }
        }
        .navigationTitle("Camera settings")
        .task {
            for await update in drone.camera.currentSettings where update.componentId == cameraID {
                settings = update.currentSettings
            }
        }
        .task {
            for await update in drone.camera.possibleSettingOptions
            where update.componentId == cameraID {
                possible = update.settingOptions
            }
        }
    }

    private func options(for setting: Camera.Setting) -> [Camera.Option] {
        possible.first { $0.settingId == setting.settingId }?.options ?? []
    }

    private func set(_ setting: Camera.Setting, to option: Camera.Option) {
        var setting = setting
        setting.option = option
        Task { [setting] in
            do {
                try await drone.camera.setSetting(componentId: cameraID, setting: setting)
                Messages.shared.post("\(setting.settingDescription): \(option.optionDescription)")
            } catch {
                Messages.shared.post("\(setting.settingDescription): \(error)")
            }
        }
    }
}
