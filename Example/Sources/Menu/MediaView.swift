import Mavsdk
import SwiftUI

struct MediaView: View {
    let drone: System
    @State private var photos: [String] = []

    var body: some View {
        List {
            RequestButton("List all photos") { try await list(.all) }
            RequestButton("List photos since connection") { try await list(.sinceConnection) }
            Section("\(photos.count) photos") {
                ForEach(photos, id: \.self) { photo in
                    VStack {
                        AsyncImage(url: URL(string: photo)) { phase in
                            if let image = phase.image {
                                image.resizable().scaledToFit()
                            } else if let error = phase.error {
                                Text(error.localizedDescription).foregroundStyle(.red)
                            } else {
                                ProgressView()
                            }
                        }
                        Text(photo).font(.caption)
                    }
                }
            }
        }
        .navigationTitle("Media")
    }

    private func list(_ range: Camera.PhotosRange) async throws {
        guard let camera = drone.camera.currentCameraList().cameras.first else {
            photos = []
            return
        }
        photos = try await drone.camera
            .listPhotos(componentId: camera.componentId, photosRange: range)
            .reversed()
            .map(\.fileUrl)
    }
}
