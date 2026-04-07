import Foundation
import SwiftUI
import Combine

@MainActor
final class AppStore: ObservableObject {
    @Published var reports: [WorkReport] = []
    @Published var teams: [Team] = []
    @Published var people: [String] = []

    private let reportsKey = "rapporti_fibra_clean_reports"
    private let teamsKey = "rapporti_fibra_clean_teams"
    private let peopleKey = "rapporti_fibra_clean_people"

    init() {
        loadAll()
        seedIfNeeded()
    }

    var defaultTeam: Team? { teams.first(where: { $0.isDefault }) }

    func makeNewReport() -> WorkReport {
        var report = WorkReport()
        if let defaultTeam { apply(team: defaultTeam, to: &report) }
        return report
    }

    func apply(team: Team, to report: inout WorkReport) {
        report.selectedTeamID = team.id
        report.teamName = team.name
        report.teamLeader = team.leaderName
        report.teamMembers = normalizedMembers(team.members)
    }

    func saveReport(_ report: WorkReport, isNew: Bool) {
        savePeopleFromReport(report)
        if isNew {
            reports.insert(report, at: 0)
        } else if let index = reports.firstIndex(where: { $0.id == report.id }) {
            reports[index] = report
        }
        persistReports()
    }

    func deleteReports(at offsets: IndexSet) {
        reports.remove(atOffsets: offsets)
        persistReports()
    }

    func addTeam(name: String, leaderName: String, members: [String], makeDefault: Bool) -> Team? {
        let cleanName = cleaned(name)
        guard !cleanName.isEmpty else { return nil }

        var newTeam = Team()
        newTeam.name = cleanName
        newTeam.leaderName = cleaned(leaderName)
        newTeam.members = normalizedMembers(members)
        newTeam.isDefault = makeDefault

        if makeDefault {
            for i in teams.indices { teams[i].isDefault = false }
        }

        teams.append(newTeam)
        teams.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        persistTeams()

        addPerson(newTeam.leaderName)
        for member in newTeam.members where !member.isEmpty { addPerson(member) }
        return newTeam
    }

    func updateTeam(_ team: Team) {
        guard let index = teams.firstIndex(where: { $0.id == team.id }) else { return }
        var updated = team
        updated.name = cleaned(updated.name)
        updated.leaderName = cleaned(updated.leaderName)
        updated.members = normalizedMembers(updated.members)

        if updated.isDefault {
            for i in teams.indices { teams[i].isDefault = false }
        }

        teams[index] = updated
        teams.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        persistTeams()
    }

    func team(with id: UUID?) -> Team? {
        guard let id else { return nil }
        return teams.first(where: { $0.id == id })
    }

    func addPerson(_ name: String) {
        let clean = cleaned(name)
        guard !clean.isEmpty else { return }
        if !people.contains(where: { $0.caseInsensitiveCompare(clean) == .orderedSame }) {
            people.append(clean)
            people.sort { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
            persistPeople()
        }
    }

    private func savePeopleFromReport(_ report: WorkReport) {
        addPerson(report.teamLeader)
        for member in report.teamMembers where !member.isEmpty { addPerson(member) }
    }

    private func normalizedMembers(_ members: [String]) -> [String] {
        let cleanedMembers = members.map(cleaned)
        let firstFive = Array(cleanedMembers.prefix(5))
        return Array((firstFive + Array(repeating: "", count: 5)).prefix(5))
    }

    private func cleaned(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func seedIfNeeded() {
        if teams.isEmpty {
            let defaultTeam = Team(
                name: "CableTO17",
                leaderName: "Hammouch",
                members: ["Morittu", "Moumen", "Salomone", "", ""],
                isDefault: true
            )
            teams = [defaultTeam]
            people = ["Hammouch", "Morittu", "Moumen", "Salomone"]
            persistTeams()
            persistPeople()
        }
    }

    private func loadAll() {
        reports = loadValue([WorkReport].self, key: reportsKey) ?? []
        teams = loadValue([Team].self, key: teamsKey) ?? []
        people = loadValue([String].self, key: peopleKey) ?? []
    }

    private func persistReports() { saveValue(reports, key: reportsKey) }
    private func persistTeams() { saveValue(teams, key: teamsKey) }
    private func persistPeople() { saveValue(people, key: peopleKey) }

    private func saveValue<T: Encodable>(_ value: T, key: String) {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(value)
            UserDefaults.standard.set(data, forKey: key)
        } catch {
            print("Errore salvataggio \(key): \(error)")
        }
    }

    private func loadValue<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(type, from: data)
        } catch {
            print("Errore caricamento \(key): \(error)")
            return nil
        }
    }
}
