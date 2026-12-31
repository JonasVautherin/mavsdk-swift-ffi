import Mavsdk
import SwiftUI

struct MapScreen: View {
    @ObservedObject private var connection = DroneConnection.shared
    @ObservedObject private var planner = MissionPlanner.shared
    @StateObject private var map = MapController()

    var body: some View {
        MapView(map: map)
            .ignoresSafeArea()
            .overlay(alignment: .bottomTrailing) {
                VStack(alignment: .trailing) {
                    Button {
                        map.centerOnDrone()
                    } label: {
                        Image(systemName: "paperplane.circle.fill").font(.largeTitle)
                    }
                    if let drone = connection.drone {
                        StatusBar(drone: drone).id(drone)
                    }
                }
                .padding()
            }
            .navigationTitle("Map")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { map.show(planner.plan) }
            .onReceive(planner.$plan) { map.show($0) }
            .task(id: connection.drone) {
                map.removeDrone()
                guard let drone = connection.drone else { return }
                for await position in drone.telemetry.position { map.moveDrone(to: position) }
            }
            .task(id: connection.drone) {
                guard let drone = connection.drone else { return }
                for await attitude in drone.telemetry.attitudeEuler {
                    map.turnDrone(toDegrees: attitude.yawDeg)
                }
            }
            .task(id: connection.drone) {
                guard let drone = connection.drone else { return }
                for await photo in drone.camera.captureInfo { map.addPhoto(at: photo.position) }
            }
    }
}
