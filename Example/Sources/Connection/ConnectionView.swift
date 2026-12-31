import SwiftUI

struct ConnectionView: View {
    @ObservedObject private var connection = DroneConnection.shared

    var body: some View {
        List {
            if connection.drone != nil {
                ConnectionStateRow()
                Button("Disconnect", role: .destructive) { connection.disconnect() }
            } else {
                Section("Select a link to connect") {
                    LinkRow(name: "PX4 simulator", url: "udpin://0.0.0.0:14540")
                    LinkRow(name: "Drone, UDP", url: "udpin://0.0.0.0:14550")
                    LinkRow(name: "Drone, TCP", url: "tcpout://192.168.1.10:5760")
                }
                if connection.url != nil {
                    Button("Cancel", role: .cancel) { connection.disconnect() }
                }
            }
        }
        .navigationTitle("Connection")
    }
}

private struct ConnectionStateRow: View {
    @ObservedObject private var connection = DroneConnection.shared
    @State private var isConnected = true

    var body: some View {
        InfoRow(
            title: "System \(connection.drone?.systemID ?? 0)",
            value: isConnected ? "Connected" : "Connection lost"
        )
        .task(id: connection.drone) {
            guard let drone = connection.drone else { return }
            for await state in drone.connectionState { isConnected = state }
        }
    }
}

private struct LinkRow: View {
    let name: String
    @State var url: String
    @ObservedObject private var connection = DroneConnection.shared

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(name).font(.headline)
                TextField("URL", text: $url)
                    .font(.subheadline)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .disabled(connection.url != nil)
            }
            if connection.url == nil {
                Button("Connect") { connection.connect(to: url) }
            } else if connection.url == url {
                ProgressView()
            }
        }
    }
}
