import SwiftUI
import CoreLocation

struct SiteEditorView: View {
    @Binding var site: DailySite
    @StateObject private var locationManager = LocationManager()
    @State private var didRequestAddress = false

    var body: some View {
        Form {
            Section("Dati cantiere") {
                TextField("Nome cantiere", text: $site.siteName)
                TextField("Indirizzo cantiere", text: $site.address)
                TextField("Punto A", text: $site.pointA)
                TextField("Punto B", text: $site.pointB)

                if !locationManager.suggestedAddress.isEmpty && site.address != locationManager.suggestedAddress {
                    Button("Usa indirizzo GPS proposto") {
                        site.address = locationManager.suggestedAddress
                    }
                }

                Button("Aggiorna indirizzo da GPS") {
                    locationManager.requestSuggestedAddress()
                }
            }

            if !site.address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || site.hasCoordinate {
                Section("Mappa") {
                    AddressMiniMapView(address: site.address, fallbackCoordinate: site.coordinate)
                }
            }

            Section("Lavori eseguiti") {
                ForEach($site.jobs) { $job in
                    NavigationLink {
                        JobEditorView(job: $job)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(job.titleText).font(.headline)
                            Text(job.compactSummary).font(.subheadline).foregroundStyle(.secondary)
                            if !job.photos.isEmpty {
                                Text("Foto: \(job.photos.count)").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete { offsets in
                    site.jobs.remove(atOffsets: offsets)
                    if site.jobs.isEmpty { site.jobs = [JobEntry()] }
                }

                Button { site.jobs.append(JobEntry()) } label: {
                    Label("Aggiungi lavoro", systemImage: "plus.circle")
                }
            }

            Section("Note cantiere") {
                TextEditor(text: $site.notes).frame(minHeight: 100)
            }
        }
        .navigationTitle(site.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if !didRequestAddress {
                didRequestAddress = true
                locationManager.requestSuggestedAddress()
            }
        }
        .onReceive(locationManager.$lastCoordinate) { coordinate in
            guard let coordinate else { return }
            site.latitude = coordinate.latitude
            site.longitude = coordinate.longitude
        }
    }
}
