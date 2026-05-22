import SwiftUI
import MapKit

@MainActor
final class MapTabViewModel: ObservableObject {
    @Published var stations: [Station] = []
    @Published var selectedProduct: WaterQualityProduct = .turbidity
    @Published var latestValues: [String: Observation] = [:]
    @Published var isLoading = false

    private let api: WaterQualityAPI

    init(api: WaterQualityAPI = MockWaterQualityAPI()) {
        self.api = api
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let list = try await api.stations()
            self.stations = list
            var latest: [String: Observation] = [:]
            for s in list {
                let obs = try await api.observations(stationId: s.id, product: selectedProduct)
                if let last = obs.last { latest[s.id] = last }
            }
            self.latestValues = latest
        } catch {
            print("MapTabViewModel load error: \(error)")
        }
    }
}

struct MapTabView: View {
    @StateObject private var vm = MapTabViewModel()

    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 35.075, longitude: -85.310),
            span: MKCoordinateSpan(latitudeDelta: 0.18, longitudeDelta: 0.18)
        )
    )
    @State private var selectedStation: Station?

    private let riverCoordinates: [CLLocationCoordinate2D] =
        MockData.riverCenterline.map { CLLocationCoordinate2D(latitude: $0.lat, longitude: $0.lon) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                productPicker
                    .padding(.horizontal)
                    .padding(.bottom, 8)

                ZStack(alignment: .bottomLeading) {
                    Map(position: $cameraPosition, selection: $selectedStation) {
                        MapPolyline(coordinates: riverCoordinates)
                            .stroke(.blue.opacity(0.85), lineWidth: 4)

                        ForEach(vm.stations) { station in
                            Marker(station.name, coordinate: station.coordinate)
                                .tint(color(forStationId: station.id))
                                .tag(station)
                        }
                    }
                    .mapStyle(.hybrid(elevation: .realistic))

                    legend
                        .padding()
                }
                .sheet(item: $selectedStation) { station in
                    StationDetailView(station: station, product: vm.selectedProduct)
                        .presentationDetents([.medium, .large])
                }
            }
            .task { await vm.load() }
            .navigationTitle("Tennessee River")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { UTCLogo() }
            }
        }
    }

    private var productPicker: some View {
        Picker("Product", selection: $vm.selectedProduct) {
            ForEach(WaterQualityProduct.allCases) { p in
                Text(p.displayName).tag(p)
            }
        }
        .pickerStyle(.segmented)
        .onChange(of: vm.selectedProduct) { _, _ in
            Task { await vm.load() }
        }
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("\(vm.selectedProduct.displayName) (\(vm.selectedProduct.unit))")
                .font(.caption.bold())
            HStack(spacing: 6) {
                legendDot(.green,  label: "low")
                legendDot(.yellow, label: "mod")
                legendDot(.orange, label: "high")
                legendDot(.red,    label: "v.high")
            }
        }
        .padding(8)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
    }

    private func legendDot(_ color: Color, label: String) -> some View {
        HStack(spacing: 3) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.caption2)
        }
    }

    private func color(forStationId id: String) -> Color {
        guard let v = vm.latestValues[id]?.value else { return .gray }
        switch vm.selectedProduct {
        case .turbidity:
            if v < 3 { return .green }
            if v < 6 { return .yellow }
            if v < 9 { return .orange }
            return .red
        case .chlorophyll:
            if v < 2 { return .green }
            if v < 4 { return .yellow }
            if v < 6 { return .orange }
            return .red
        }
    }
}

#Preview {
    MapTabView()
}
