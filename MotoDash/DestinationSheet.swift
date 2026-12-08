import SwiftUI
import MapKit

struct DestinationSheet: View {
    @Environment(\.dismiss) private var dismiss
    let mapApp: MapApp

    @State private var query = ""
    @State private var results: [MKMapItem] = []
    @State private var isSearching = false
    @State private var errorText: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 10) {
                        TextField("¿A dónde vas?", text: $query)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .submitLabel(.search)
                            .onSubmit(search)

                        Button(action: search) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .disabled(trimmedQuery.isEmpty || isSearching)
                    }
                }

                if isSearching {
                    Section {
                        HStack(spacing: 12) {
                            ProgressView()
                            Text("Buscando…")
                        }
                    }
                }

                if let errorText {
                    Section {
                        Text(errorText)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }

                if !results.isEmpty {
                    Section("Resultados") {
                        ForEach(results.indices, id: \.self) { index in
                            let item = results[index]
                            Button {
                                MapLauncher.open(
                                    mapApp,
                                    destination: item.placemark.coordinate,
                                    name: item.name
                                )
                                dismiss()
                            } label: {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(item.name ?? "Destino")
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    if let subtitle = item.placemark.title, subtitle != item.name {
                                        Text(subtitle)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                    }
                                }
                            }
                        }
                    }
                }

                Section {
                    Button {
                        MapLauncher.open(mapApp)
                        dismiss()
                    } label: {
                        Label("Abrir \(mapApp.title) sin destino", systemImage: "map")
                    }
                }
            }
            .navigationTitle("Navegar con \(mapApp.shortTitle)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func search() {
        guard !trimmedQuery.isEmpty, !isSearching else { return }
        isSearching = true
        errorText = nil
        results = []

        Task {
            do {
                let request = MKLocalSearch.Request()
                request.naturalLanguageQuery = trimmedQuery
                let response = try await MKLocalSearch(request: request).start()
                await MainActor.run {
                    results = response.mapItems
                    isSearching = false
                    if results.isEmpty {
                        errorText = "No se encontraron resultados."
                    }
                }
            } catch {
                await MainActor.run {
                    errorText = "Error al buscar: \(error.localizedDescription)"
                    isSearching = false
                }
            }
        }
    }
}
