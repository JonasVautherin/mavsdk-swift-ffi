# MAVSDK for Swift (test build)

A test build of the new Swift bindings of [MAVSDK](https://github.com/mavlink/MAVSDK), for iOS 16+ and macOS 13+. They call the C++ library directly, without gRPC, and use `async`/`await`.

This repository is temporary, and will move to [MAVSDK-Swift](https://github.com/mavlink/MAVSDK-Swift).

## Use it in an app

In `Package.swift`:

```swift
.package(url: "https://github.com/JonasVautherin/mavsdk-swift-ffi", branch: "main")
```

Or in the `project.yml` of [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```yaml
packages:
  Mavsdk:
    url: https://github.com/JonasVautherin/mavsdk-swift-ffi
    branch: main
targets:
  MyApp:
    dependencies:
      - package: Mavsdk
```

Then:

```swift
import Mavsdk

let mavsdk = Mavsdk(componentType: .groundStation)
try await mavsdk.addAnyConnection("udpin://0.0.0.0:14540")
let drone = try await mavsdk.firstAutopilot(timeout: .seconds(10))

try await drone.action.arm()
try await drone.action.takeoff()

for await position in drone.telemetry.position {
    print("altitude: \(position.relativeAltitudeM) m")
}
```

An iOS app needs `NSLocalNetworkUsageDescription` in its `Info.plist` to reach a drone on the network.

## Run the example

[`Example/`](Example) is an app for iPhone and iPad, with telemetry, actions, missions, camera and a map. It is a port of [MAVSDK-Swift-Example](https://github.com/mavlink/MAVSDK-Swift-Example).

```sh
brew install xcodegen
cd Example
xcodegen
open MavsdkExample.xcodeproj
```

To run it on a device, set your team in _Signing & Capabilities_.

In the simulator, "PX4 simulator" connects to a [PX4 SITL](https://docs.px4.io/main/en/simulation/) that runs on the same Mac. For a device, PX4 has to send to the address of the device.

## Limitations

- Apple silicon only: there is no build for Intel Macs, nor for their iOS simulators. If Xcode builds for `x86_64` anyway, set `EXCLUDED_ARCHS[sdk=iphonesimulator*]` to `x86_64`, as in [`Example/project.yml`](Example/project.yml).
- The library is committed here as `cmavsdk.xcframework`. Releases will download it instead.
- There are no debug symbols (dSYM), so crash reports only show addresses inside of MAVSDK. Xcode warns about it when uploading an app. Releases will have them.
