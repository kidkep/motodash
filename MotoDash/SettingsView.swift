import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage("mapApp") private var mapAppRaw = MapApp.apple.rawValue
    @AppStorage("musicApp") private var musicAppRaw = MusicApp.spotify.rawValue
    @AppStorage("phoneName") private var phoneName = "Llamar"
    @AppStorage("phoneNumber") private var phoneNumber = ""
    @AppStorage("waName") private var waName = "WhatsApp"
    @AppStorage("waNumber") private var waNumber = ""

    private var selectedMap: MapApp {
        MapApp(rawValue: mapAppRaw) ?? .apple
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("App de navegación", selection: $mapAppRaw) {
                        ForEach(MapApp.allCases) { app in
                            Text(app.isInstalled ? app.title : "\(app.title) (no instalada)")
                                .tag(app.rawValue)
                        }
                    }

                    ForEach(MapApp.allCases) { app in
                        Button {
                            MapLauncher.open(app)
                        } label: {
                            HStack {
                                Text("Probar \(app.title)")
                                Spacer()
                                Text(app.isInstalled ? "Instalada" : "No instalada")
                                    .font(.caption)
                                    .foregroundStyle(app.isInstalled ? .green : .secondary)
                            }
                        }
                    }
                } header: {
                    Text("Mapa")
                } footer: {
                    Text("El mapa grande siempre es Apple Maps. Este ajuste elige qué app se abre al pulsar Navegar.")
                }

                Section("Música") {
                    Picker("App de música", selection: $musicAppRaw) {
                        ForEach(MusicApp.allCases) { app in
                            Text(app.title).tag(app.rawValue)
                        }
                    }
                }

                Section {
                    TextField("Nombre del botón", text: $phoneName)
                    TextField("Número de teléfono", text: $phoneNumber)
                        .keyboardType(.phonePad)
                } header: {
                    Text("Teléfono")
                } footer: {
                    Text("Si dejas el número vacío, el botón abre el marcador.")
                }

                Section {
                    TextField("Nombre del botón", text: $waName)
                    TextField("Número con prefijo (ej. 34600111222)", text: $waNumber)
                        .keyboardType(.phonePad)
                } header: {
                    Text("WhatsApp")
                } footer: {
                    Text("Sin número, el botón abre WhatsApp. Con número, abre el chat de ese contacto.")
                }

                Section {
                    Text("""
                    Para que el Enfoque de conducción se active solo al abrir MotoDash:

                    1. Abre Atajos → Automatización → + → App.
                    2. Elige MotoDash y “Al abrirse”.
                    3. Añade la acción “Definir Enfoque” → Conducción → Hasta que lo desactive.
                    4. Desactiva “Preguntar antes de ejecutar” y guarda.

                    iOS no permite a una app activar el Enfoque directamente; se hace con esta automatización.
                    """)
                    .font(.footnote)

                    Button {
                        PhoneLauncher.openShortcuts()
                    } label: {
                        Label("Abrir Atajos", systemImage: "bolt.fill")
                    }
                } header: {
                    Text("Enfoque automático")
                }

                Section {
                    Text("MotoDash \(appVersion) · Proyecto personal")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text("No es CarPlay ni está afiliado a Apple. Uso responsable: configura la ruta antes de arrancar.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Ajustes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") { dismiss() }
                }
            }
        }
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1"
    }
}
