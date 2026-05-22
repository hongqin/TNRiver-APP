import Foundation

protocol WaterQualityAPI {
    func stations() async throws -> [Station]
    func observations(stationId: String, product: WaterQualityProduct) async throws -> [Observation]
}

struct MockWaterQualityAPI: WaterQualityAPI {
    func stations() async throws -> [Station] {
        try? await Task.sleep(nanoseconds: 150_000_000)
        return MockData.stations
    }

    func observations(stationId: String, product: WaterQualityProduct) async throws -> [Observation] {
        try? await Task.sleep(nanoseconds: 150_000_000)
        return MockData.observations(for: stationId, product: product)
    }
}

// Skeleton of the production client. Swap MockWaterQualityAPI for this once
// the REST endpoints described in
// qin-writings/app_development_writeup_for_azad_2026-05-15.docx are live.
//
// struct RestWaterQualityAPI: WaterQualityAPI {
//     let baseURL: URL
//     let session: URLSession = .shared
//     var bearerToken: String?
//
//     func stations() async throws -> [Station] {
//         let request = signed(URLRequest(url: baseURL.appending(path: "v1/stations")))
//         let (data, _) = try await session.data(for: request)
//         return try JSONDecoder().decode([Station].self, from: data)
//     }
//
//     func observations(stationId: String, product: WaterQualityProduct) async throws -> [Observation] {
//         var components = URLComponents(url: baseURL.appending(path: "v1/observations"),
//                                        resolvingAgainstBaseURL: false)!
//         components.queryItems = [
//             URLQueryItem(name: "station_id", value: stationId),
//             URLQueryItem(name: "product",    value: product.rawValue),
//         ]
//         let request = signed(URLRequest(url: components.url!))
//         let (data, _) = try await session.data(for: request)
//         return try JSONDecoder().decode([Observation].self, from: data)
//     }
//
//     private func signed(_ request: URLRequest) -> URLRequest {
//         var r = request
//         if let token = bearerToken {
//             r.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
//         }
//         r.addValue("application/json", forHTTPHeaderField: "Accept")
//         return r
//     }
// }
