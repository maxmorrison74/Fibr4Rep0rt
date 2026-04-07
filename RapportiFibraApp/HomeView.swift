import SwiftUI

struct HomeView: View {
    @StateObject private var store = AppStore()
    @State private var showNewReport = false
    @State private var showTeamManager = false

    var body: some View {
        NavigationStack {
            List {
                Section("Configurazione") {
                    HStack {
                        Text("Squadra di default")
                        Spacer()
                        Text(store.defaultTeam?.name ?? "Nessuna")
                            .foregroundStyle(.secondary)
                    }

                    Button {
                        showTeamManager = true
                    } label: {
                        Label("Gestisci squadre e personale", systemImage: "person.3")
                    }
                }

                Section("Rapporti salvati") {
                    if store.reports.isEmpty {
                        ContentUnavailableView("Nessun rapporto salvato", systemImage: "doc.text")
                    } else {
                        ForEach(store.reports) { report in
                            NavigationLink {
                                ReportEditorView(store: store, report: report, isNew: false)
                            } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(report.displayTitle).font(.headline)
                                    Text(WorkReport.dateFormatter.string(from: report.date))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    Text("Cantieri: \(report.sites.count)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete(perform: store.deleteReports)
                    }
                }

                Section("Recap materiale utilizzato") {
                    MaterialRecapView(reports: store.reports)
                }
            }
            .navigationTitle("Rapporti Fibra")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showNewReport = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showNewReport) {
                NavigationStack {
                    ReportEditorView(store: store, report: store.makeNewReport(), isNew: true)
                }
            }
            .sheet(isPresented: $showTeamManager) {
                NavigationStack {
                    TeamManagerView(store: store)
                }
            }
        }
    }
}
