import MapKit
import Mavsdk
import SwiftUI

struct MapView: UIViewRepresentable {
    let map: MapController

    func makeUIView(context: Context) -> MKMapView { map.view }
    func updateUIView(_ view: MKMapView, context: Context) {}
}

/// Draws the drone, the mission and the photos.
@MainActor
final class MapController: NSObject, ObservableObject, MKMapViewDelegate {
    private final class PhotoCircle: MKCircle {}

    let view = MKMapView()
    private var drone: MKPointAnnotation?
    private var droneYaw: Float = 0
    private var missionOverlays: [any MKOverlay] = []

    override init() {
        super.init()
        view.delegate = self
        zoom(to: MissionPlanner.shared.mapCenter)
    }

    // MARK: - Drone

    func moveDrone(to position: Telemetry.Position) {
        let coordinate = CLLocationCoordinate2D(
            latitude: position.latitudeDeg, longitude: position.longitudeDeg)
        guard CLLocationCoordinate2DIsValid(coordinate) else { return }
        if let drone {
            drone.coordinate = coordinate
        } else {
            let drone = MKPointAnnotation()
            drone.coordinate = coordinate
            self.drone = drone
            view.addAnnotation(drone)
            zoom(to: coordinate)
        }
    }

    func turnDrone(toDegrees yaw: Float) {
        droneYaw = yaw
        if let drone, let droneView = view.view(for: drone) { turn(droneView) }
    }

    func removeDrone() {
        if let drone { view.removeAnnotation(drone) }
        drone = nil
    }

    func centerOnDrone() {
        if let drone { zoom(to: drone.coordinate) }
    }

    private func turn(_ droneView: MKAnnotationView) {
        droneView.transform = CGAffineTransform(rotationAngle: CGFloat(droneYaw) * .pi / 180)
    }

    private func zoom(to coordinate: CLLocationCoordinate2D) {
        view.setRegion(
            MKCoordinateRegion(
                center: coordinate, latitudinalMeters: 300, longitudinalMeters: 300),
            animated: false)
    }

    // MARK: - Mission and photos

    func show(_ plan: Mission.MissionPlan?) {
        view.removeOverlays(missionOverlays)
        missionOverlays = []
        let coordinates = (plan?.missionItems ?? [])
            .map { CLLocationCoordinate2D(latitude: $0.latitudeDeg, longitude: $0.longitudeDeg) }
            .filter(CLLocationCoordinate2DIsValid)
        guard !coordinates.isEmpty else { return }

        let line = MKPolyline(coordinates: coordinates, count: coordinates.count)
        missionOverlays = [line] + coordinates.map { MKCircle(center: $0, radius: 1) }
        view.addOverlays(missionOverlays)
        let margin = UIEdgeInsets(top: 60, left: 60, bottom: 160, right: 60)
        view.setVisibleMapRect(line.boundingMapRect, edgePadding: margin, animated: true)
    }

    func addPhoto(at position: Camera.Position) {
        let coordinate = CLLocationCoordinate2D(
            latitude: position.latitudeDeg, longitude: position.longitudeDeg)
        guard CLLocationCoordinate2DIsValid(coordinate) else { return }
        view.addOverlay(PhotoCircle(center: coordinate, radius: 1))
    }

    // MARK: - MKMapViewDelegate

    func mapView(_ mapView: MKMapView, viewFor annotation: any MKAnnotation) -> MKAnnotationView? {
        guard annotation === drone else { return nil }
        let droneView = MKAnnotationView(annotation: annotation, reuseIdentifier: nil)
        droneView.image = UIImage(named: "drone")
        droneView.frame.size = CGSize(width: 40, height: 40)
        turn(droneView)
        return droneView
    }

    func mapView(_ mapView: MKMapView, rendererFor overlay: any MKOverlay) -> MKOverlayRenderer {
        if overlay is MKPolyline {
            let renderer = MKPolylineRenderer(overlay: overlay)
            renderer.strokeColor = .systemBlue
            renderer.lineWidth = 3
            return renderer
        }
        let renderer = MKCircleRenderer(overlay: overlay)
        renderer.strokeColor = overlay is PhotoCircle ? .systemOrange : .systemBlue
        renderer.lineWidth = 3
        return renderer
    }

    func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
        MissionPlanner.shared.mapCenter = mapView.centerCoordinate
    }
}
