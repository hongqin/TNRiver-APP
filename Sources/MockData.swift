import Foundation

enum MockData {
    // Five monitoring stations along the Tennessee River near Chattanooga.
    static let stations: [Station] = [
        Station(id: "TN-CHA-01", name: "Chickamauga Dam",         latitude: 35.103, longitude: -85.234),
        Station(id: "TN-CHA-02", name: "Downtown Chattanooga",    latitude: 35.056, longitude: -85.309),
        Station(id: "TN-CHA-03", name: "Moccasin Bend",           latitude: 35.050, longitude: -85.340),
        Station(id: "TN-CHA-04", name: "Williams Island",         latitude: 35.110, longitude: -85.380),
        Station(id: "TN-CHA-05", name: "Tennessee River Mile 465",latitude: 35.030, longitude: -85.250),
    ]

    // Approximate Tennessee River centerline through Chattanooga.
    static let riverCenterline: [(lat: Double, lon: Double)] = [
        (35.115, -85.225),
        (35.103, -85.234),
        (35.085, -85.255),
        (35.070, -85.280),
        (35.056, -85.309),
        (35.050, -85.340),
        (35.080, -85.365),
        (35.110, -85.380),
        (35.130, -85.410),
    ]

    static func observations(
        for stationId: String,
        product: WaterQualityProduct,
        count: Int = 30
    ) -> [Observation] {
        let base: Double = product == .turbidity ? 6.0 : 4.0
        let amplitude: Double = product == .turbidity ? 3.0 : 2.5
        let calendar = Calendar.current
        let now = Date()
        var seed = abs(stationId.hashValue &+ product.rawValue.hashValue)

        return (0..<count).map { i -> Observation in
            let date = calendar.date(byAdding: .day, value: -i * 10, to: now) ?? now
            let phase = Double(i) * 0.4
            seed = (seed &* 1103515245 &+ 12345) & 0x7FFFFFFF
            let jitter = (Double(seed % 1000) / 1000.0 - 0.5) * 0.8
            let value = max(0.1, base + amplitude * (sin(phase) + jitter))
            let sensor: SatelliteSensor = [.landsat, .sentinel, .planetscope][i % 3]
            let uncertainty = 0.4 + (Double(seed % 600) / 1000.0)
            return Observation(
                stationId: stationId,
                date: date,
                product: product,
                value: value,
                sensor: sensor,
                uncertainty: uncertainty
            )
        }.reversed()
    }
}
