import Combine
import CoreLocation
import Mavsdk

/// The mission that is shown on the map and can be uploaded.
@MainActor
final class MissionPlanner: ObservableObject {
    static let shared = MissionPlanner()

    @Published private(set) var selected: SampleMission?
    @Published private(set) var plan: Mission.MissionPlan?

    /// Follows the map.
    var mapCenter = CLLocationCoordinate2D(latitude: 47.397742, longitude: 8.545594)

    func select(_ mission: SampleMission?) {
        selected = mission
        moveToMapCenter()
    }

    func moveToMapCenter() {
        plan = selected?.plan(around: mapCenter)
    }

    func show(downloaded: Mission.MissionPlan) {
        selected = nil
        plan = downloaded
    }

    func clear() {
        selected = nil
        plan = nil
    }
}
