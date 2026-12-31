import Mavsdk
import SwiftUI

/// The most important values, on top of the map.
struct StatusBar: View {
    let drone: System
    @State private var altitude: Float?
    @State private var battery: Float?
    @State private var photos: Int32 = 0
    @State private var progress = Mission.MissionProgress(current: 0, total: 0)

    var body: some View {
        HStack(alignment: .top, spacing: 20) {
            item("altitude", altitude.map { String(format: "%.0f m", $0) } ?? "–")
            item("battery", battery?.asPercentage ?? "–")
            item("photos", "\(photos)")
            item("mission", "\(progress.current)/\(progress.total)")
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
        .task {
            for await position in drone.telemetry.position { altitude = position.relativeAltitudeM }
        }
        .task { for await update in drone.telemetry.battery { battery = update.remainingPercent } }
        .task { for await photo in drone.camera.captureInfo { photos = photo.index } }
        .task { for await update in drone.mission.missionProgress { progress = update } }
    }

    private func item(_ title: String, _ value: String) -> some View {
        VStack {
            Text(value).font(.title3.monospacedDigit().weight(.semibold))
            Text(title).font(.caption2)
        }
    }
}
