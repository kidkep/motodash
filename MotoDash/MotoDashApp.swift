import SwiftUI

@main
struct MotoDashApp: App {
    @StateObject private var location = LocationService()

    var body: some Scene {
        WindowGroup {
            DashboardView()
                .environmentObject(location)
                .preferredColorScheme(.dark)
        }
    }
}
