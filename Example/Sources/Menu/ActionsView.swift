import Mavsdk
import SwiftUI

struct ActionsView: View {
    let drone: System

    var body: some View {
        List {
            RequestButton("Arm") { try await drone.action.arm() }
            RequestButton("Disarm") { try await drone.action.disarm() }
            RequestButton("Take off") { try await drone.action.takeoff() }
            RequestButton("Land") { try await drone.action.land() }
            RequestButton("Return to launch") { try await drone.action.returnToLaunch() }
            RequestButton("Set return altitude to 40 m") {
                try await drone.action.setReturnToLaunchAltitude(relativeAltitudeM: 40)
            }
        }
        .navigationTitle("Actions")
    }
}
