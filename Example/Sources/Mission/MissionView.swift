import Mavsdk
import SwiftUI

struct MissionView: View {
    private struct NothingSelected: Error, CustomStringConvertible {
        let description = "select a mission first"
    }

    let drone: System
    @ObservedObject private var planner = MissionPlanner.shared

    var body: some View {
        List {
            Section("Missions") {
                ForEach(SampleMission.allCases, id: \.self) { mission in
                    Button {
                        planner.select(planner.selected == mission ? nil : mission)
                    } label: {
                        HStack {
                            Text(mission.title)
                            Spacer()
                            if planner.selected == mission { Image(systemName: "checkmark") }
                        }
                    }
                }
                Button("Move mission to the centre of the map") { planner.moveToMapCenter() }
                    .disabled(planner.selected == nil)
            }
            Section("Actions") {
                RequestButton("Upload") { try await upload() }
                RequestButton("Cancel upload") { try drone.mission.cancelMissionUpload() }
                RequestButton("Arm and start") {
                    try await drone.action.arm()
                    try await drone.mission.startMission()
                }
                RequestButton("Start") { try await drone.mission.startMission() }
                RequestButton("Pause") { try await drone.mission.pauseMission() }
                RequestButton("Go to first item") {
                    try await drone.mission.setCurrentMissionItem(index: 0)
                }
                RequestButton("Download") {
                    planner.show(downloaded: try await drone.mission.downloadMission())
                }
                RequestButton("Clear") {
                    try await drone.mission.clearMission()
                    planner.clear()
                }
                RequestButton("Return to launch after mission") {
                    try drone.mission.setReturnToLaunchAfterMission(enable: true)
                }
                RequestButton("Stay after mission") {
                    try drone.mission.setReturnToLaunchAfterMission(enable: false)
                }
            }
        }
        .navigationTitle("Mission")
    }

    private func upload() async throws {
        guard let plan = planner.plan else { throw NothingSelected() }
        for try await update in drone.mission.uploadMissionWithProgress(missionPlan: plan) {
            Messages.shared.post("Uploading: \(Int(update.progress * 100))%")
        }
    }
}
