import SwiftUI
import Charts

struct ChartsTabView: View {
    private let api: WaterQualityAPI = MockWaterQualityAPI()

    @State private var stations: [Station] = MockData.stations
    @State private var selectedStation: Station = MockData.stations[1]
    @State private var selectedProduct: WaterQualityProduct = .turbidity
    @State private var observations: [Observation] = []
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack {
                    Text("Station").font(.callout).foregroundStyle(.secondary)
                    Spacer()
                    Picker("Station", selection: $selectedStation) {
                        ForEach(stations) { s in Text(s.name).tag(s) }
                    }
                    .pickerStyle(.menu)
                }
                .padding(.horizontal)

                Picker("Product", selection: $selectedProduct) {
                    ForEach(WaterQualityProduct.allCases) { p in
                        Text(p.displayName).tag(p)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                chart
                    .frame(height: 280)
                    .padding(.horizontal)

                summary
                    .padding(.horizontal)

                Spacer()
            }
            .padding(.top)
            .task(id: "\(selectedStation.id)-\(selectedProduct.rawValue)") {
                isLoading = true
                self.observations = (try? await api.observations(
                    stationId: selectedStation.id,
                    product: selectedProduct
                )) ?? []
                isLoading = false
            }
            .navigationTitle("Time Series")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { UTCLogo() }
            }
        }
    }

    private var chart: some View {
        Chart(observations) { obs in
            LineMark(
                x: .value("Date", obs.date),
                y: .value(selectedProduct.displayName, obs.value)
            )
            .foregroundStyle(.blue.opacity(0.7))
            .interpolationMethod(.monotone)

            PointMark(
                x: .value("Date", obs.date),
                y: .value(selectedProduct.displayName, obs.value)
            )
            .foregroundStyle(by: .value("Sensor", obs.sensor.rawValue))
            .symbolSize(70)
        }
        .chartYAxisLabel(selectedProduct.unit)
        .chartLegend(position: .bottom)
    }

    private var summary: some View {
        let values = observations.map(\.value)
        let latest = observations.last
        return HStack {
            stat(title: "Latest",  value: latest.map { String(format: "%.2f", $0.value) } ?? "—")
            Divider().frame(height: 32)
            stat(title: "Mean",    value: values.isEmpty ? "—" : String(format: "%.2f", values.reduce(0, +) / Double(values.count)))
            Divider().frame(height: 32)
            stat(title: "Max",     value: values.max().map { String(format: "%.2f", $0) } ?? "—")
            Divider().frame(height: 32)
            stat(title: "Sensor",  value: latest?.sensor.rawValue ?? "—")
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
    }

    private func stat(title: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.callout.bold())
            Text(title).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ChartsTabView()
}
