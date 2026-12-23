import SwiftUI
import MapKit

struct SavedPlacesView: View {
    @ObservedObject var controller: LocationController
    @State private var showAddSheet = false
    @State private var newName = ""
    @State private var newLat = "10.7769"
    @State private var newLon = "106.7494"

    var body: some View {
        NavigationStack {
            List {
                ForEach(controller.sortedPlacesByDistance, id: \.place.id) { item in
                    NavigationLink {
                        PlaceDetailView(place: item.place, distanceText: controller.distanceText(to: item.place))
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "cat.fill")
                                .foregroundStyle(.orange)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.place.name).font(.headline)
                                Text(String(format: "%.4f, %.4f", item.place.latitude, item.place.longitude))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(controller.distanceText(to: item.place))
                                    .font(.caption.bold())
                                    .foregroundStyle(.orange)
                                if item.place.visitCount > 0 {
                                    Text("\(item.place.visitCount) visits")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                .onDelete(perform: controller.deletePlace)
            }
            .navigationTitle("Saved Places")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { EditButton() }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAddSheet = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                NavigationStack {
                    Form {
                        TextField("Place name", text: $newName)
                        TextField("Latitude", text: $newLat).keyboardType(.decimalPad)
                        TextField("Longitude", text: $newLon).keyboardType(.decimalPad)
                    }
                    .navigationTitle("New Cat Spot")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { showAddSheet = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                if let lat = Double(newLat), let lon = Double(newLon) {
                                    controller.addPlace(
                                        name: newName,
                                        coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon)
                                    )
                                    newName = ""
                                    showAddSheet = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct PlaceDetailView: View {
    let place: Place
    let distanceText: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "cat.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.orange)

            Text(place.name).font(.largeTitle.bold())
            Text("Distance: \(distanceText) • Visits: \(place.visitCount)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Map(initialPosition: .region(MKCoordinateRegion(
                center: place.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            ))) {
                Marker(place.name, coordinate: place.coordinate).tint(.orange)
            }
            .frame(height: 240)
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Spacer()
        }
        .padding()
        .navigationTitle("Place Details")
    }
}
