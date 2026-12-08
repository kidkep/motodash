import SwiftUI
import MapKit

struct MapPanel: View {
    @EnvironmentObject private var location: LocationService
    let mapApp: MapApp

    @State private var camera: MapCameraPosition = .automatic
    @State private var showDestination = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            Map(position: $camera) {
                UserAnnotation()
            }
            .mapStyle(.standard(elevation: .flat, emphasis: .muted, pointsOfInterest: .excludingAll, showsTraffic: true))
            .overlay(alignment: .bottomTrailing) {
                Button {
                    showDestination = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                            .font(.system(size: 22, weight: .bold))
                        Text("Navegar")
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                    }
                    .foregroundStyle(.black)
                    .padding(.horizontal, 26)
                    .padding(.vertical, 16)
                    .background(Theme.accent, in: Capsule())
                    .shadow(color: Theme.accent.opacity(0.40), radius: 14, y: 4)
                }
                .padding(20)
            }

            VStack(alignment: .leading, spacing: 8) {
                ClockView()
                HStack(spacing: 10) {
                    SpeedBadge(kmh: location.speedKmh)
                    if location.location == nil {
                        Text("Buscando GPS…")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.7))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.black.opacity(0.4), in: Capsule())
                    }
                }
            }
            .padding(20)
        }
        .background(Theme.panel)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Theme.stroke, lineWidth: 1)
        )
        .onReceive(location.$location) { newLocation in
            guard let coordinate = newLocation?.coordinate else { return }
            withAnimation(.easeInOut(duration: 0.5)) {
                camera = .region(
                    MKCoordinateRegion(
                        center: coordinate,
                        span: MKCoordinateSpan(latitudeDelta: 0.006, longitudeDelta: 0.006)
                    )
                )
            }
        }
        .sheet(isPresented: $showDestination) {
            DestinationSheet(mapApp: mapApp)
        }
    }
}

struct ClockView: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(context.date, format: .dateTime.hour().minute())
                    .font(.system(size: 54, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)

                Text(context.date, format: .dateTime.weekday(.wide).day().month(.abbreviated))
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.65))
                    .lineLimit(1)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(.black.opacity(0.38), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.5), radius: 12, y: 4)
        }
    }
}

struct SpeedBadge: View {
    let kmh: Double

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text("\(Int(kmh.rounded()))")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .monospacedDigit()
            Text("km/h")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.6))
        }
        .foregroundStyle(Theme.accent)
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .background(.black.opacity(0.45), in: Capsule())
    }
}
