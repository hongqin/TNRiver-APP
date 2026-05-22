import SwiftUI
import Charts

struct StationDetailView: View {
    let station: Station
    let product: WaterQualityProduct

    private let api: WaterQualityAPI = MockWaterQualityAPI()

    @State private var observations: [Observation] = []
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header

                    if let latest = observations.last {
                        latestValueBlock(latest)
                    }

                    Chart(observations) { obs in
                        LineMark(
                            x: .value("Date", obs.date),
                            y: .value(product.displayName, obs.value)
                        )
                        .foregroundStyle(.blue)
                        .interpolationMethod(.monotone)
                    }
                    .frame(height: 180)

                    sensorBreakdown
                }
                .padding()
            }
            .navigationTitle(station.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { UTCLogo(height: 24) }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                self.observations = (try? await api.observations(
                    stationId: station.id,
                    product: product
                )) ?? []
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(station.id).font(.caption.monospaced()).foregroundStyle(.secondary)
            Text(String(format: "%.4f°N, %.4f°W",
                        station.latitude,
                        abs(station.longitude)))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func latestValueBlock(_ latest: Observation) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(String(format: "%.2f", latest.value))
                    .font(.system(size: 44, weight: .semibold, design: .rounded))
                Text(product.unit).foregroundStyle(.secondary)
            }
            Text("\(product.displayName) · \(latest.sensor.rawValue) · \(latest.date.formatted(date: .abbreviated, time: .omitted))")
                .font(.footnote)
                .foregroundStyle(.secondary)
            if let u = latest.uncertainty {
                Text(String(format: "± %.2f %@", u, product.unit))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var sensorBreakdown: some View {
        let bySensor = Dictionary(grouping: observations, by: \.sensor)
        return VStack(alignment: .leading, spacing: 6) {
            Text("Per-sensor count").font(.subheadline.bold())
            ForEach(SatelliteSensor.allCases) { s in
                HStack {
                    Text(s.rawValue)
                    Spacer()
                    Text("\(bySensor[s]?.count ?? 0) obs")
                        .foregroundStyle(.secondary)
                }
                .font(.callout)
            }
        }
    }
}

#Preview {
    StationDetailView(station: MockData.stations[0], product: .turbidity)
}
