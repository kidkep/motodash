import SwiftUI

struct SideBarView: View {
    @ObservedObject var battery: BatteryService

    @AppStorage("musicApp") private var musicAppRaw = MusicApp.spotify.rawValue
    @AppStorage("phoneName") private var phoneName = "Llamar"
    @AppStorage("phoneNumber") private var phoneNumber = ""
    @AppStorage("waName") private var waName = "WhatsApp"
    @AppStorage("waNumber") private var waNumber = ""

    @State private var showSettings = false

    private var musicApp: MusicApp {
        MusicApp(rawValue: musicAppRaw) ?? .spotify
    }

    var body: some View {
        VStack(spacing: 12) {
            header

            BigTile(
                title: musicApp == .spotify ? "Spotify" : "Música",
                subtitle: "Abrir reproductor",
                icon: "music.note",
                tint: Theme.accentAlt
            ) {
                MusicLauncher.open(musicApp)
            }

            BigTile(
                title: phoneName.isEmpty ? "Llamar" : phoneName,
                subtitle: phoneNumber.isEmpty ? "Abrir teléfono" : phoneNumber,
                icon: "phone.fill",
                tint: Theme.accent
            ) {
                PhoneLauncher.call(phoneNumber)
            }

            BigTile(
                title: waName.isEmpty ? "WhatsApp" : waName,
                subtitle: waNumber.isEmpty ? "Abrir WhatsApp" : waNumber,
                icon: "message.fill",
                tint: Color(red: 0.15, green: 0.90, blue: 0.45)
            ) {
                PhoneLauncher.whatsApp(waNumber)
            }

            Spacer(minLength: 8)

            footer
        }
        .padding(.vertical, 4)
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("MotoDash")
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.text)
                Text("MODO MOTO")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .tracking(1.6)
                    .foregroundStyle(Theme.secondary)
            }

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: battery.symbolName)
                    .font(.system(size: 18, weight: .semibold))
                Text("\(battery.level)%")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
            .foregroundStyle(battery.charging ? Theme.accent : Theme.text)

            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Theme.text)
                    .padding(10)
                    .background(Theme.panel, in: Circle())
            }
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 2)
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Image(systemName: "location.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.accent)
            Text("GPS y datos activos · Enfoque en Ajustes")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.panel.opacity(0.6), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct BigTile: View {
    let title: String
    let subtitle: String
    let icon: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 46)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)
                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.secondary.opacity(0.6))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 15)
            .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
            .background(Theme.panel, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Theme.stroke, lineWidth: 1)
            )
        }
        .buttonStyle(TileButtonStyle())
    }
}

struct TileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
