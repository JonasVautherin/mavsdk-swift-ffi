import Combine
import Mavsdk

/// Connects to one drone at a time.
@MainActor
final class DroneConnection: ObservableObject {
    static let shared = DroneConnection()

    /// Set once a drone is found.
    @Published private(set) var drone: System?
    /// Set from `connect` until `disconnect`.
    @Published private(set) var url: String?

    private var mavsdk: Mavsdk?
    private var connecting: Task<Void, Never>?
    private var closing: Task<Void, Never>?

    func connect(to url: String) {
        disconnect()
        self.url = url
        let mavsdk = Mavsdk(componentType: .groundStation)
        self.mavsdk = mavsdk

        connecting = Task { [closing] in
            // The previous connection may still use the same port.
            await closing?.value
            do {
                try await mavsdk.addAnyConnection(url)
                Messages.shared.post("Waiting for a drone on \(url)")
                let drone = try await mavsdk.firstAutopilot(timeout: .seconds(60))
                guard !Task.isCancelled else { return }
                self.drone = drone
                Messages.shared.post("Connected to system \(drone.systemID)")
            } catch {
                guard !Task.isCancelled else { return }
                Messages.shared.post("Could not connect: \(error)")
                disconnect()
            }
        }
    }

    func disconnect() {
        connecting?.cancel()
        connecting = nil
        drone = nil
        url = nil
        if let mavsdk {
            self.mavsdk = nil
            // Waits for the threads of MAVSDK, so not on the main thread.
            closing = Task.detached { mavsdk.close() }
        }
    }
}
