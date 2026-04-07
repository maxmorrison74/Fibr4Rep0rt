import SwiftUI

struct ExportedPDF: Identifiable {
    let id = UUID()
    let url: URL
}

struct ReportEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: AppStore
    @State var report: WorkReport
    let isNew: Bool

    @State private var showAddTeam = false
    @State private var showShare = false
    @State private var showTeamMembers = false
    @State private var exportedPDF: ExportedPDF?

    var body: some View {
        Form {
            Section("Squadra") {
                Picker("Squadra salvata", selection: $report.selectedTeamID) {
                    Text("Nessuna").tag(Optional<UUID>.none)
                    ForEach(store.teams) { team in
                        Text(team.name).tag(Optional(team.id))
                    }
                }
                .onChange(of: report.selectedTeamID) { _, newValue in
                    guard let selectedTeam = store.team(with: newValue) else { return }
                    store.apply(team: selectedTeam, to: &report)
                }

                Button("Aggiungi nuova squadra") { showAddTeam = true }
                DatePicker("Data", selection: $report.date, displayedComponents: .date)
                TextField("Nome squadra", text: $report.teamName)
                NamePickerRow(title: "Caposquadra", selectedValue: $report.teamLeader, options: store.people)
            }

            Section("Componenti squadra") {
                Button(showTeamMembers ? "Nascondi componenti" : "Modifica componenti") { showTeamMembers.toggle() }
                if showTeamMembers {
                    ForEach(report.teamMembers.indices, id: \.self) { index in
                        NamePickerRow(title: "Componente \(index + 1)", selectedValue: $report.teamMembers[index], options: store.people)
                    }
                }
            }

            Section("Cantieri giornalieri") {
                ForEach($report.sites) { $site in
                    NavigationLink { SiteEditorView(site: $site) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(site.displayName).font(.headline)
                            Text(site.address.isEmpty ? "Tocca per aprire il cantiere" : site.address)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text("Lavori: \(site.jobs.count)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete { offsets in
                    report.sites.remove(atOffsets: offsets)
                    if report.sites.isEmpty { report.sites = [DailySite()] }
                }

                Button { report.sites.append(DailySite()) } label: {
                    Label("Aggiungi cantiere", systemImage: "plus.circle")
                }
            }

            Section("Note generali") {
                TextEditor(text: $report.generalNotes).frame(minHeight: 100)
            }

            Section {
                Button(isNew ? "Salva rapporto" : "Aggiorna rapporto") {
                    store.saveReport(report, isNew: isNew)
                    dismiss()
                }.frame(maxWidth: .infinity)

                Button("Condividi riepilogo") { showShare = true }.frame(maxWidth: .infinity)

                Button("Esporta PDF") {
                    if let url = PDFExporter.export(report: report) {
                        exportedPDF = ExportedPDF(url: url)
                    }
                }.frame(maxWidth: .infinity)
            }
        }
        .navigationTitle(isNew ? "Nuovo rapporto" : "Modifica rapporto")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Chiudi") { dismiss() } } }
        .sheet(isPresented: $showAddTeam) {
            NavigationStack { TeamCreationView(store: store) { team in store.apply(team: team, to: &report) } }
        }
        .sheet(isPresented: $showShare) { ActivityView(items: [report.summaryText]) }
        .sheet(item: $exportedPDF) { exported in ActivityView(items: [exported.url]) }
    }
}
