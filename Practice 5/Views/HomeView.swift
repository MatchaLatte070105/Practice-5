import SwiftUI

struct HomeView: View {
    @ObservedObject var controller: LocationController

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Cat status banner
                HStack(spacing: 12) {
                    Image(systemName: "cat.fill")
                        .font(.title2)
                        .foregroundStyle(.orange)
                        .padding(10)
                        .background(Circle().fill(Color.orange.opacity(0.15)))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(controller.isTracking ? "Whisker Radar Active" : "Cat Nap Mode")
                            .font(.headline)
                        if let nearest = controller.nearestPlace {
                            Text("Nearest: \(nearest.place.name) (\(Int(nearest.distance)) m)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Smart Location Tracker")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 14).fill(Color(.systemBackground)))

                // Location info card
                VStack(spacing: 8) {
                    row("Latitude", String(format: "%.4f", controller.latitude))
                    row("Longitude", String(format: "%.4f", controller.longitude))
                    row("Accuracy", String(format: "%.1f m", controller.accuracy))
                    row(
                        "Permission",
                        controller.authorizationStatusText,
                        color: controller.isAuthorized ? .green : .red
                    )
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 14).fill(Color(.systemBackground)))

                // Controls
                HStack(spacing: 12) {
                    Button {
                        controller.startUpdatingLocation()
                    } label: {
                        Label("Start", systemImage: "pawprint.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)

                    Button {
                        controller.stopUpdatingLocation()
                    } label: {
                        Label("Stop", systemImage: "stop.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                Button {
                    controller.dropPinAtCurrentLocation()
                } label: {
                    Label("Drop Cat Pin Here", systemImage: "mappin.and.ellipse")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.orange)

                Spacer()
            }
            .padding()
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Purr-fect Tracker")
        }
    }

    private func row(_ title: String, _ value: String, color: Color = .primary) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(title).foregroundStyle(.secondary)
                Spacer()
                Text(value).fontWeight(.medium).foregroundStyle(color)
            }
            Divider()
        }
    }
}
