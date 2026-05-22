# TN River Water Quality: iOS Prototype

Prototype native-iOS client for the NASA RIA Extension proposal (UTC lead,
ODU subaward). It exists to demonstrate the **mobile-app component** described
in `../qin-writings/app_development_writeup_for_azad_2026-05-15.docx`: a
SwiftUI app that talks to the same REST back-end as the project GIS Dashboard,
shows turbidity / chlorophyll estimates along the Tennessee River near
Chattanooga, TN, and lets the user drill into per-station time series.

Stack: SwiftUI, MapKit (`Map(position:selection:)`), Swift Charts, async/await.
Targets iOS 17+. Verified against the Xcode 26.5 / iOS 26.5 SDK installed on
this machine.

## Open it in Xcode

Pick one of the two paths below.

### Option 1: xcodegen (one command, recommended)

```bash
brew install xcodegen
cd ios_prototype
xcodegen generate
open TNRiverApp.xcodeproj
```

Then in Xcode: pick an iPhone simulator and hit Run.

### Option 2: New Project in Xcode (no extra tools)

1. Open Xcode.
2. **File → New → Project → iOS → App**.
3. Product Name `TNRiverApp`, Interface **SwiftUI**, Language **Swift**, Storage **None**, tests off.
4. Save the new project inside `ios_prototype/` (so it sits next to `Sources/`).
5. Delete the auto-generated `ContentView.swift` and `TNRiverAppApp.swift` Xcode created.
6. Drag every file from `Sources/` into the Xcode project navigator (uncheck "Copy items if needed" if you want to keep the originals in `Sources/`).
7. Build and run on the iPhone simulator.

## Heads-up: CLI toolchain

Building from inside **Xcode.app works**. Building from the command line via
`xcodebuild` does **not** on this machine right now, for two unrelated reasons
(both system-level, not project bugs):

1. `xcode-select` points at Command Line Tools rather than the full Xcode:

   ```bash
   sudo xcode-select -s /Applications/Xcode.app
   ```

2. CoreSimulator on the system is older than the version Xcode 26.5 expects
   (the CLI reports `CoreSimulator is out of date. Current version
   (1051.50.0) is older than build version (1051.54.0)`), and the iOS 26.5
   simulator runtime is not installed locally. To unblock CLI builds:

   ```bash
   sudo xcodebuild -runFirstLaunch       # re-register CoreSimulator
   xcodebuild -downloadPlatform iOS      # fetch the iOS simulator runtime
   ```

   A logout or restart often clears the CoreSimulator drift if those don't.

For day-to-day use, just `open TNRiverApp.xcodeproj` in Xcode and run from
there — Xcode.app uses its bundled CoreSimulator and is not affected by either
issue.

## Layout

```
ios_prototype/
├── Sources/
│   ├── TNRiverAppApp.swift       @main App entry
│   ├── ContentView.swift         TabView shell (Map / Charts / About)
│   ├── MapTabView.swift          MapKit map, river polyline, station pins
│   ├── ChartsTabView.swift       Swift Charts per-station time series
│   ├── StationDetailView.swift   Map-pin tap → station detail sheet
│   ├── Models.swift              Station, Observation, product / sensor enums
│   ├── MockData.swift            Mocked stations and observations
│   ├── APIClient.swift           WaterQualityAPI protocol + mock impl + REST skeleton
│   ├── Assets.xcassets/          Asset catalog (AccentColor, AppIcon)
│   └── Preview Content/          SwiftUI preview asset catalog
├── Project.yml                   xcodegen spec (Option 1)
└── README.md
```

## What the prototype shows

- **Map tab.** TN River centerline polyline through Chattanooga, monitoring
  stations as map pins colored by the current product value, segmented control
  to switch between turbidity and chlorophyll-a, in-map legend.
- **Time-Series tab.** Per-station, per-product line chart with each point
  color-coded by satellite sensor (Landsat 8/9, Sentinel-2, PlanetScope).
  Summary card with latest / mean / max / latest-sensor.
- **Station detail sheet.** Tap any map pin: large-number "latest value",
  uncertainty band, mini chart, and per-sensor observation counts.
- **About tab.** Project framing, role split, and a callout that the demo
  data is synthetic.

## Where the production wiring plugs in

`Sources/APIClient.swift` defines the `WaterQualityAPI` protocol and a
`MockWaterQualityAPI` implementation. The file also contains a commented-out
`RestWaterQualityAPI` skeleton that hits the versioned `/v1/stations` and
`/v1/observations` endpoints described in the application-development
write-up, with `Authorization: Bearer <jwt>` and JSON decoding. Swapping the
prototype to live data is a single-file change: implement `RestWaterQualityAPI`,
swap `MockWaterQualityAPI()` for `RestWaterQualityAPI(baseURL: …)` in the
view models, and the rest of the app keeps working unchanged.

Other follow-on work (out of scope for the prototype):

- COG-derived turbidity / chlorophyll tile overlay on the map (`MKTileOverlay`
  pointed at the TiTiler / GeoServer endpoints).
- OAuth 2.0 sign-in with `ASWebAuthenticationSession`, JWT storage in Keychain.
- Offline cache with SwiftData or SQLite; background sync for field use.
- APNs push notifications for user-defined threshold crossings.
- App Store / TestFlight distribution via Fastlane.

## Provenance

Drafted 2026-05-15 as part of the NASA RIA Extension subaward package. Owned
by Hong Qin (ODU). See `../memory/session_notes_2026-05-15.md` for the session
context.
