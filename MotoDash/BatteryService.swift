import Foundation
import UIKit
import Combine

final class BatteryService: ObservableObject {
    @Published var level: Int = 0
    @Published var charging = false

    private var observers: [NSObjectProtocol] = []

    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        refresh()

        let center = NotificationCenter.default
        let names: [Notification.Name] = [
            UIDevice.batteryLevelDidChangeNotification,
            UIDevice.batteryStateDidChangeNotification
        ]
        for name in names {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.refresh()
            })
        }
    }

    deinit {
        let center = NotificationCenter.default
        observers.forEach { center.removeObserver($0) }
    }

    func refresh() {
        let device = UIDevice.current
        let raw = device.batteryLevel
        if raw < 0 {
            level = 0
        } else {
            level = Int((max(0, min(1, raw)) * 100).rounded())
        }
        charging = device.batteryState == .charging || device.batteryState == .full
    }

    var symbolName: String {
        if charging { return "battery.100.bolt" }
        switch level {
        case 88...: return "battery.100"
        case 63...: return "battery.75"
        case 38...: return "battery.50"
        case 13...: return "battery.25"
        default: return "battery.0"
        }
    }
}
