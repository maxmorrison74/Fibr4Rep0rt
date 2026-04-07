import SwiftUI

struct TeamManagerView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: AppStore
    @State private var showNewTeam = false

    var body: some View {
        List {
            Section("Squadre salvate") {
                ForEach(store.teams) { team in
                    NavigationLink {
                        TeamDetailView(store: store, team: team)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(team.name.isEmpty ? "Squadra senza nome" : team.name).font(.headline)
                                if team.isDefault {
                                    Text("Default").font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(Color.blue.opacity(0.15))
                                        .clipShape(Capsule())
                                }
                            }
                            Text("Caposquadra: \(team.leaderName.isEmpty ? "-" : team.leaderName)").font(.subheadline).foregroundStyle(.secondary)
                        }.padding(.vertical, 4)
                    }
                }
            }

            Section("Personale salvato") {
                if store.people.isEmpty {
                    Text("Nessun nome salvato").foregroundStyle(.secondary)
                } else {
                    ForEach(store.people, id: \.self) { person in Text(person) }
                }
            }
        }
        .navigationTitle("Squadre e personale")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { Button("Chiudi") { dismiss() } }
            ToolbarItem(placement: .topBarTrailing) { Button("Nuova squadra") { showNewTeam = true } }
        }
        .sheet(isPresented: $showNewTeam) {
            NavigationStack { TeamCreationView(store: store, onSave: nil) }
        }
    }
}

struct TeamDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: AppStore
    @State var team: Team
    @State private var showMembers = false

    var body: some View {
        Form {
            Section("Dati squadra") {
                TextField("Nome squadra", text: $team.name)
                NamePickerRow(title: "Caposquadra", selectedValue: $team.leaderName, options: store.people)
                Toggle("Usa come squadra di default", isOn: $team.isDefault)
            }

            Section("Componenti") {
                Button(showMembers ? "Nascondi componenti" : "Modifica componenti") { showMembers.toggle() }
                if showMembers {
                    ForEach(team.members.indices, id: \.self) { index in
                        NamePickerRow(title: "Componente \(index + 1)", selectedValue: $team.members[index], options: store.people)
                    }
                }
            }

            Section {
                Button("Salva modifiche") {
                    store.updateTeam(team)
                    dismiss()
                }.frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Dettaglio squadra")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TeamCreationView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: AppStore
    var onSave: ((Team) -> Void)?

    @State private var name: String = ""
    @State private var leaderName: String = ""
    @State private var members: [String] = ["", "", "", "", ""]
    @State private var isDefault: Bool = false
    @State private var showMembers = false

    var body: some View {
        Form {
            Section("Nuova squadra") {
                TextField("Nome squadra", text: $name)
                NamePickerRow(title: "Caposquadra", selectedValue: $leaderName, options: store.people)
                Toggle("Imposta come default", isOn: $isDefault)
            }

            Section("Componenti") {
                Button(showMembers ? "Nascondi componenti" : "Modifica componenti") { showMembers.toggle() }
                if showMembers {
                    ForEach(members.indices, id: \.self) { index in
                        NamePickerRow(title: "Componente \(index + 1)", selectedValue: $members[index], options: store.people)
                    }
                }
            }

            Section {
                Button("Salva squadra") {
                    guard let team = store.addTeam(name: name, leaderName: leaderName, members: members, makeDefault: isDefault) else { return }
                    onSave?(team)
                    dismiss()
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Nuova squadra")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Chiudi") { dismiss() } } }
    }
}
