import Foundation
import CoreLocation

enum WaterQualityProduct: String, CaseIterable, Identifiable, Hashable {
    case turbidity
    case chlorophyll

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .turbidity:   return "Turbidity"
        case .chlorophyll: return "Chlorophyll-a"
        }
    }

    var unit: String {
        switch self {
        case .turbidity:   return "NTU"
        case .chlorophyll: return "µg/L"
        }
    }
}

enum SatelliteSensor: String, CaseIterable, Identifiable, Hashable {
    case landsat     = "Landsat 8/9"
    case sentinel    = "Sentinel-2"
    case planetscope = "PlanetScope"

    var id: String { rawValue }
}

struct Station: Identifiable, Hashable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct Observation: Identifiable, Hashable {
    let id = UUID()
    let stationId: String
    let date: Date
    let product: WaterQualityProduct
    let value: Double
    let sensor: SatelliteSensor
    let uncertainty: Double?
}
