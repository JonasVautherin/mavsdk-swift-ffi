import SwiftUI

struct MenuView: View {
    private enum Page: CaseIterable {
        case connection, telemetry, actions, mission, camera, media

        var icon: String {
            switch self {
            case .connection: "arrow.up.arrow.down"
            case .telemetry: "antenna.radiowaves.left.and.right"
            case .actions: "play"
            case .mission: "point.topleft.down.curvedto.point.bottomright.up"
            case .camera: "camera"
            case .media: "photo.on.rectangle"
            }
        }
    }

    @ObservedObject private var connection = DroneConnection.shared
    @State private var page = Page.connection

    var body: some View {
        VStack {
            if let drone = connection.drone {
                Picker("Page", selection: $page) {
                    ForEach(Page.allCases, id: \.self) { page in
                        Image(systemName: page.icon).tag(page)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                switch page {
                case .connection: ConnectionView()
                case .telemetry: TelemetryView(drone: drone)
                case .actions: ActionsView(drone: drone)
                case .mission: MissionView(drone: drone)
                case .camera: CameraView(drone: drone)
                case .media: MediaView(drone: drone)
                }
            } else {
                ConnectionView()
            }
            MessageBar()
        }
        .listStyle(.plain)
        .navigationBarTitleDisplayMode(.inline)
    }
}
