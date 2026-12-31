import Mavsdk
import SwiftUI

struct TelemetryView: View {
    let drone: System

    var body: some View {
        List {
            LiveRow("Flight mode", drone.telemetry.flightMode)
            LiveRow("Armed", drone.telemetry.armed) { $0 ? "Armed" : "Disarmed" }
            LiveRow("Position", drone.telemetry.position) {
                String(format: "%.7f, %.7f", $0.latitudeDeg, $0.longitudeDeg)
            }
            LiveRow("Altitude", drone.telemetry.position) {
                String(
                    format: "absolute: %.1f m\nrelative: %.1f m",
                    $0.absoluteAltitudeM, $0.relativeAltitudeM)
            }
            LiveRow("Attitude", drone.telemetry.attitudeEuler) {
                String(
                    format: "roll: %.1f°\npitch: %.1f°\nyaw: %.1f°",
                    $0.rollDeg, $0.pitchDeg, $0.yawDeg)
            }
            LiveRow("Battery", drone.telemetry.battery) {
                $0.remainingPercent.asPercentage + String(format: ", %.1f V", $0.voltageV)
            }
            LiveRow("GPS", drone.telemetry.gpsInfo) {
                "\($0.fixType), \($0.numSatellites) satellites"
            }
            LiveRow("Landed state", drone.telemetry.landedState)
            LiveRow("Health", drone.telemetry.health) { health in
                [
                    ("gyrometer", health.isGyrometerCalibrationOk),
                    ("accelerometer", health.isAccelerometerCalibrationOk),
                    ("magnetometer", health.isMagnetometerCalibrationOk),
                    ("local position", health.isLocalPositionOk),
                    ("global position", health.isGlobalPositionOk),
                    ("home position", health.isHomePositionOk),
                    ("armable", health.isArmable),
                ]
                .map { "\($0): \($1 ? "✓" : "✗")" }
                .joined(separator: "\n")
            }
        }
        .navigationTitle("Telemetry")
    }
}
