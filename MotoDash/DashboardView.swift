import SwiftUI
import UIKit

struct DashboardView: View {
    @EnvironmentObject private var location: LocationService
    @Environment(\.scenePhase) private var scenePhase

    @StateObject private var battery = BatteryService()
    @AppStorage("mapApp") private var mapAppRaw = MapApp.apple.rawValue

    private var mapApp: MapApp {
        MapApp(rawValue: mapAppRaw) ?? .apple
    }

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: 14) {
                MapPanel(mapApp: mapApp)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                SideBarView(battery: battery)
                    .frame(width: max(290, min(340, proxy.size.width * 0.30)))
            }
            .padding(14)
        }
        .background(Theme.background.ignoresSafeArea())
        .onAppear {
            location.start()
            battery.refresh()
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .onChange(of: scenePhase) { _, phase in
            UIApplication.shared.isIdleTimerDisabled = (phase == .active)
            if phase == .active {
                location.start()
                battery.refresh()
            }
        }
        .preferredColorScheme(.dark)
        .persistentSystemOverlays(.hidden)
    }
}
