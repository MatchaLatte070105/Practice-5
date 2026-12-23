import SwiftUI

struct ContentView: View {
    @StateObject private var controller = LocationController()

    var body: some View {
        TabView {
            HomeView(controller: controller)
                .tabItem { Label("Home", systemImage: "house.fill") }

            MapScreenView(controller: controller)
                .tabItem { Label("Map", systemImage: "map.fill") }

            SavedPlacesView(controller: controller)
                .tabItem { Label("Saved Places", systemImage: "list.bullet") }
        }
        .tint(.orange)
    }
}
