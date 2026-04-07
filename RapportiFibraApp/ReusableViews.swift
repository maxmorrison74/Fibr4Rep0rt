import SwiftUI
import UIKit
import MapKit
import CoreLocation

struct NamePickerRow: View {
    let title: String
    @Binding var selectedValue: String
    let options: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Menu {
                if !options.isEmpty {
                    ForEach(options, id: \.self) { option in
                        Button(option) { selectedValue = option }
                    }
                }
            } label: {
                HStack {
                    Text(title)
                    Spacer()
                    Text(selectedValue.isEmpty ? "Seleziona" : selectedValue)
                        .foregroundStyle(selectedValue.isEmpty ? .secondary : .primary)
                        .lineLimit(1)
                }
            }

            TextField("Oppure scrivi", text: $selectedValue)
        }
    }
}

struct NumericTextField: View {
    let title: String
    @Binding var text: String

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.secondarySystemBackground))

            VStack(spacing: 6) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                TextField("", text: $text)
                    .keyboardType(.numbersAndPunctuation)
                    .multilineTextAlignment(.center)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
        }
        .frame(minHeight: 70)
    }
}

struct FiberTypeOverrideView: View {
    let defaultFiber: FiberType?
    @Binding var selectedFiber: FiberType?

    var body: some View {
        if let defaultFiber {
            Section("Tipo fibra") {
                HStack {
                    Text("Predefinita")
                    Spacer()
                    Text(defaultFiber.rawValue)
                        .foregroundStyle(.secondary)
                }

                Picker("Forza tipo fibra", selection: $selectedFiber) {
                    Text("Usa predefinita").tag(Optional<FiberType>.none)
                    ForEach(FiberType.allCases) { fiber in
                        Text(fiber.rawValue).tag(Optional(fiber))
                    }
                }
            }
        }
    }
}

struct AddressMiniMapView: View {
    let address: String
    let fallbackCoordinate: CLLocationCoordinate2D?

    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 45.0703, longitude: 7.6869),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    @State private var coordinate: CLLocationCoordinate2D?
    @State private var isLoading = false
    @State private var errorText: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let coordinate {
                Map(position: .constant(.region(region))) {
                    Marker(address.isEmpty ? "Cantiere" : address, coordinate: coordinate)
                }
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            } else if isLoading {
                HStack {
                    ProgressView()
                    Text("Ricerca indirizzo...")
                        .foregroundStyle(.secondary)
                }
            } else if let errorText {
                Text(errorText)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { geocodeAddress() }
        .onChange(of: address) { _, _ in geocodeAddress() }
    }

    private func geocodeAddress() {
        let trimmed = address.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmed.isEmpty, let fallbackCoordinate {
            coordinate = fallbackCoordinate
            region = MKCoordinateRegion(
                center: fallbackCoordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
            )
            errorText = nil
            isLoading = false
            return
        }

        guard !trimmed.isEmpty else {
            coordinate = nil
            errorText = nil
            return
        }

        isLoading = true
        errorText = nil

        CLGeocoder().geocodeAddressString(trimmed) { placemarks, _ in
            DispatchQueue.main.async {
                isLoading = false
                if let location = placemarks?.first?.location {
                    let coord = location.coordinate
                    coordinate = coord
                    region = MKCoordinateRegion(
                        center: coord,
                        span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
                    )
                } else if let fallbackCoordinate {
                    coordinate = fallbackCoordinate
                    region = MKCoordinateRegion(
                        center: fallbackCoordinate,
                        span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
                    )
                } else {
                    coordinate = nil
                    errorText = "Indirizzo non trovato"
                }
            }
        }
    }
}

struct MaterialRecapView: View {
    let reports: [WorkReport]

    private var totals: [(String, String)] {
        var fibra = 0.0
        var minitubo = 0.0
        var box = 0.0
        var corrugatoBianco = 0.0
        var corrugatoNero = 0.0
        var clips = 0.0
        var vitiTasselli = 0.0
        var fascette = 0.0
        var giunti1212 = 0.0
        var giunti1214 = 0.0

        for report in reports {
            for site in report.sites {
                for job in site.jobs {
                    fibra += Self.number(from: job.fiberMeters)
                    minitubo += Self.number(from: job.minituboMeters)
                    box += Self.number(from: job.boxCount)
                    corrugatoBianco += Self.number(from: job.whiteCorrugatedMeters)
                    corrugatoNero += Self.number(from: job.blackCorrugatedMeters)
                    clips += Self.number(from: job.corrugatedClips)
                    vitiTasselli += Self.number(from: job.screwsAndWallPlugs)
                    fascette += Self.number(from: job.cableTies)
                    giunti1212 += Self.number(from: job.joints1212)
                    giunti1214 += Self.number(from: job.joints1214)
                }
            }
        }

        return [
            ("Metri fibra", Self.format(fibra)),
            ("Metri minitubo", Self.format(minitubo)),
            ("Box", Self.format(box)),
            ("Corrugato bianco", Self.format(corrugatoBianco)),
            ("Corrugato nero", Self.format(corrugatoNero)),
            ("Clips corrugato", Self.format(clips)),
            ("Viti e tasselli", Self.format(vitiTasselli)),
            ("Fascette", Self.format(fascette)),
            ("Giunti 12-12", Self.format(giunti1212)),
            ("Giunti 12-14", Self.format(giunti1214))
        ]
    }

    var body: some View {
        if reports.isEmpty {
            Text("Nessun materiale registrato per ora")
                .foregroundStyle(.secondary)
        } else {
            ForEach(totals, id: \.0) { item in
                HStack {
                    Text(item.0)
                    Spacer()
                    Text(item.1)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private static func number(from text: String) -> Double {
        let normalized = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
        return Double(normalized) ?? 0
    }

    private static func format(_ value: Double) -> String {
        if value == floor(value) {
            return String(Int(value))
        }
        return String(format: "%.2f", value)
    }
}

struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
