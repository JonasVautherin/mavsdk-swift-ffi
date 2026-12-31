import SwiftUI

/// The menu next to the map, or on an iPhone, the menu with a link to the map.
struct MainView: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var columns = NavigationSplitViewVisibility.all

    var body: some View {
        if sizeClass == .compact {
            NavigationStack {
                MenuView()
                    .toolbar {
                        NavigationLink {
                            MapScreen()
                        } label: {
                            Label("Map", systemImage: "map")
                        }
                    }
            }
        } else {
            NavigationSplitView(columnVisibility: $columns) {
                NavigationStack { MenuView() }
            } detail: {
                MapScreen()
            }
            .navigationSplitViewStyle(.balanced)
        }
    }
}
