import Foundation
import CoreLocation

struct Place: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var visitCount: Int
    var lastVisitedAt: Date?

    init(
        id: UUID = UUID(),
        name: String,
        coordinate: CLLocationCoordinate2D,
        visitCount: Int = 0,
        lastVisitedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
        self.visitCount = visitCount
        self.lastVisitedAt = lastVisitedAt
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }

    static let samplePlaces: [Place] = [
        Place(name: "HCMUTE", coordinate: CLLocationCoordinate2D(latitude: 10.8506, longitude: 106.7719)),
        Place(name: "Ben Thanh Market", coordinate: CLLocationCoordinate2D(latitude: 10.7725, longitude: 106.6997)),
        Place(name: "Suoi Tien Park", coordinate: CLLocationCoordinate2D(latitude: 10.8731, longitude: 106.8185))
    ]
}
