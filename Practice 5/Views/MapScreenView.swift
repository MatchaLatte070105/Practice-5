import SwiftUI
import MapKit

struct MapScreenView: View {
    @ObservedObject var controller: LocationController
    @State private var cameraPosition: MapCameraPosition = .automatic

    var body: some View {
        NavigationStack {
            Map(position: $cameraPosition) {
                UserAnnotation()

                ForEach(controller.places) { place in
                    Annotation(place.name, coordinate: place.coordinate) {
                        VStack(spacing: 2) {
                            Image(systemName: "cat.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.orange)
                                .background(Circle().fill(.white))
                            Text(place.name)
                                .font(.caption2.bold())
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(.ultraThinMaterial, in: Capsule())
                        }
                    }
                }
            }
            .mapStyle(.standard)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding()
            .navigationTitle("Cat Map")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if let nearest = controller.nearestPlace {
                            withAnimation {
                                cameraPosition = .region(MKCoordinateRegion(
                                    center: nearest.place.coordinate,
                                    span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
                                ))
                            }
                        }
                    } label: {
                        Label("Nearest", systemImage: "scope")
                    }
                }
            }
        }
    }
}
