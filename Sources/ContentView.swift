import SwiftUI

struct ContentView: View {
    enum Tab: Hashable { case map, charts, info }

    @State private var selection: Tab = .map

    var body: some View {
        TabView(selection: $selection) {
            MapTabView()
                .tabItem { Label("Map", systemImage: "map") }
                .tag(Tab.map)

            ChartsTabView()
                .tabItem { Label("Time Series", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(Tab.charts)

            InfoTabView()
                .tabItem { Label("About", systemImage: "info.circle") }
                .tag(Tab.info)
        }
    }
}

struct InfoTabView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Tennessee River Water Quality")
                        .font(.title.bold())

                    Text("Prototype iOS client for the NASA RIA Extension proposal (UTC lead, ODU subaward). Shows multi-sensor turbidity and chlorophyll-a estimates derived from Landsat, Sentinel-2, and PlanetScope imagery along the Tennessee River near Chattanooga, TN.")

                    GroupBox("Demo data") {
                        Text("Observations shown here are synthetic. The production client will pull from the same REST API that powers the project GIS Dashboard, with OAuth 2.0 / JWT auth and Cloud-Optimized GeoTIFF tile overlays.")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }

                    GroupBox("Roles") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("ODU (H. Qin): AI/ML modeling, app/mobile-prototype lead.")
                            Text("UTC (A. Hossain): science lead, GIS Dashboard, field validation.")
                        }
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("About")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { UTCLogo() }
            }
        }
    }
}

#Preview {
    ContentView()
}
