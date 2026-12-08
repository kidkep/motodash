import Foundation
import UIKit
import CoreLocation

// MARK: - Apps de mapa

enum MapApp: String, CaseIterable, Identifiable {
    case apple
    case google
    case waze

    var id: String { rawValue }

    var title: String {
        switch self {
        case .apple: return "Apple Maps"
        case .google: return "Google Maps"
        case .waze: return "Waze"
        }
    }

    var shortTitle: String {
        switch self {
        case .apple: return "Apple"
        case .google: return "Google"
        case .waze: return "Waze"
        }
    }

    var scheme: String {
        switch self {
        case .apple: return "maps"
        case .google: return "comgooglemaps"
        case .waze: return "waze"
        }
    }

    var isInstalled: Bool {
        guard let url = URL(string: "\(scheme)://") else { return false }
        return UIApplication.shared.canOpenURL(url)
    }
}

enum MapLauncher {
    static func open(_ app: MapApp, destination: CLLocationCoordinate2D? = nil, name: String? = nil) {
        switch app {
        case .apple:
            openApple(destination: destination, name: name)
        case .google:
            openGoogle(destination: destination)
        case .waze:
            openWaze(destination: destination)
        }
    }

    private static func openApple(destination: CLLocationCoordinate2D?, name: String?) {
        var components = URLComponents(string: "maps://")
        var items: [URLQueryItem] = []
        if let destination {
            items.append(URLQueryItem(name: "daddr", value: "\(destination.latitude),\(destination.longitude)"))
        }
        if let name, !name.isEmpty {
            items.append(URLQueryItem(name: "q", value: name))
        }
        components?.queryItems = items.isEmpty ? nil : items
        if let url = components?.url {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }

    private static func openGoogle(destination: CLLocationCoordinate2D?) {
        var components = URLComponents(string: "comgooglemaps://")
        var items: [URLQueryItem] = [URLQueryItem(name: "directionsmode", value: "driving")]
        if let destination {
            items.append(URLQueryItem(name: "daddr", value: "\(destination.latitude),\(destination.longitude)"))
        }
        components?.queryItems = items
        guard let url = components?.url else { return }

        UIApplication.shared.open(url, options: [:]) { success in
            guard !success else { return }
            var web = "https://www.google.com/maps/dir/?api=1&travelmode=driving"
            if let destination {
                web += "&destination=\(destination.latitude),\(destination.longitude)"
            }
            if let webURL = URL(string: web) {
                UIApplication.shared.open(webURL, options: [:], completionHandler: nil)
            }
        }
    }

    private static func openWaze(destination: CLLocationCoordinate2D?) {
        var components = URLComponents(string: "waze://")
        if let destination {
            components?.queryItems = [
                URLQueryItem(name: "ll", value: "\(destination.latitude),\(destination.longitude)"),
                URLQueryItem(name: "navigate", value: "yes")
            ]
        }
        if let url = components?.url {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
}

// MARK: - Música

enum MusicApp: String, CaseIterable, Identifiable {
    case spotify
    case appleMusic = "music"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .spotify: return "Spotify"
        case .appleMusic: return "Música (Apple)"
        }
    }

    var scheme: String {
        switch self {
        case .spotify: return "spotify"
        case .appleMusic: return "music"
        }
    }
}

enum MusicLauncher {
    static func open(_ app: MusicApp) {
        if let url = URL(string: "\(app.scheme)://"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
            return
        }
        // Si la app elegida no está instalada, abrimos la que haya.
        let fallback = app == .spotify ? MusicApp.appleMusic : MusicApp.spotify
        if let url = URL(string: "\(fallback.scheme)://"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
}

// MARK: - Teléfono y WhatsApp

enum PhoneLauncher {
    static func call(_ number: String) {
        let digits = number.filter { "0123456789+*#".contains($0) }
        guard !digits.isEmpty, let url = URL(string: "tel://\(digits)") else {
            if let dialer = URL(string: "tel://") {
                UIApplication.shared.open(dialer, options: [:], completionHandler: nil)
            }
            return
        }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }

    static func whatsApp(_ number: String) {
        let digits = number.filter { $0.isNumber }
        var target = "whatsapp://send"
        if !digits.isEmpty {
            target += "?phone=\(digits)"
        }
        if let url = URL(string: target), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        } else if let web = URL(string: digits.isEmpty ? "https://www.whatsapp.com" : "https://wa.me/\(digits)") {
            UIApplication.shared.open(web, options: [:], completionHandler: nil)
        }
    }

    static func openShortcuts() {
        if let url = URL(string: "shortcuts://") {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
}
