import Foundation
import CoreLocation
import Combine

final class LocationController: NSObject, ObservableObject {
    @Published var currentLocation: CLLocation?
    @Published var accuracy: Double = 0.0
    @Published var authorizationStatus: CLAuthorizationStatus
    @Published var isTracking: Bool = false
    @Published var places: [Place] = []
    @Published var selectedPlaceID: UUID?

    private let manager = CLLocationManager()
    private let storageKey = "saved_cat_places_v1"

    override init() {
        self.authorizationStatus = manager.authorizationStatus
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        loadPlaces()
    }

    var latitude: Double { currentLocation?.coordinate.latitude ?? 10.8506 }
    var longitude: Double { currentLocation?.coordinate.longitude ?? 106.7719 }

    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }

    var authorizationStatusText: String {
        switch authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways: return "Authorized"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        case .notDetermined: return "Not Determined"
        @unknown default: return "Unknown"
        }
    }

    var sortedPlacesByDistance: [(place: Place, distance: CLLocationDistance?)] {
        guard let current = currentLocation else {
            return places.map { ($0, nil) }
        }
        return places
            .map { ($0, current.distance(from: $0.location)) }
            .sorted { ($0.1 ?? .greatestFiniteMagnitude) < ($1.1 ?? .greatestFiniteMagnitude) }
    }

    var nearestPlace: (place: Place, distance: CLLocationDistance)? {
        guard let first = sortedPlacesByDistance.first, let dist = first.distance else { return nil }
        return (first.place, dist)
    }

    func distanceText(to place: Place) -> String {
        guard let current = currentLocation else { return "--" }
        let meters = current.distance(from: place.location)
        return meters >= 1000
            ? String(format: "%.2f km", meters / 1000)
            : String(format: "%.0f m", meters)
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func startUpdatingLocation() {
        if authorizationStatus == .notDetermined {
            requestPermission()
        }
        manager.startUpdatingLocation()
        isTracking = true
    }

    func stopUpdatingLocation() {
        manager.stopUpdatingLocation()
        isTracking = false
    }

    func addPlace(name: String, coordinate: CLLocationCoordinate2D) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        places.append(Place(name: trimmed, coordinate: coordinate))
        savePlaces()
    }

    func dropPinAtCurrentLocation(name: String? = nil) {
        let coord = currentLocation?.coordinate ?? CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        let title = name?.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = (title?.isEmpty == false) ? title! : "Cat Spot #\(places.count + 1)"
        addPlace(name: finalName, coordinate: coord)
    }

    func deletePlace(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            places.remove(at: index)
        }
        savePlaces()
    }

    private func checkProximityCheckIns(from location: CLLocation) {
        var changed = false
        for i in places.indices {
            let dist = location.distance(from: places[i].location)
            let recentlyVisited = places[i].lastVisitedAt.map { Date().timeIntervalSince($0) < 300 } ?? false
            if dist <= 150 && !recentlyVisited {
                places[i].visitCount += 1
                places[i].lastVisitedAt = Date()
                changed = true
            }
        }
        if changed { savePlaces() }
    }

    private func savePlaces() {
        if let data = try? JSONEncoder().encode(places) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadPlaces() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([Place].self, from: data),
           !decoded.isEmpty {
            places = decoded
        } else {
            places = Place.samplePlaces
        }
    }
}

extension LocationController: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        currentLocation = latest
        accuracy = latest.horizontalAccuracy
        checkProximityCheckIns(from: latest)
    }
}
