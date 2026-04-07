import Foundation
import CoreLocation

enum JobType: String, CaseIterable, Codable, Identifiable {
    case collegamentoSecondario = "Collegamento secondario"
    case posaFibraCamPalazzo = "Posa fibra CAM palazzo"
    case adduzione = "Adduzione"

    var id: String { rawValue }

    var shortDescription: String {
        switch self {
        case .collegamentoSecondario:
            return "Box, fibra, viti+tasselli, clips, corrugato, fascette"
        case .posaFibraCamPalazzo:
            return "Fibra, minitubo, giunti 12-12 / 12-14, fascette"
        case .adduzione:
            return "Minitubo, giunti, box, corrugato, clips, viti+tasselli, fascette"
        }
    }
}

enum FiberType: String, CaseIterable, Codable, Identifiable {
    case grigia12 = "Fibra grigia 12"
    case nera24 = "Fibra nera 24"

    var id: String { rawValue }
}


struct JobPhoto: Identifiable, Codable, Equatable {
    var id = UUID()
    var imageData: Data
    var createdAt: Date = Date()
}

struct Team: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String = ""
    var leaderName: String = ""
    var members: [String] = ["", "", "", "", ""]
    var isDefault: Bool = false
}

struct JobEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    var type: JobType = .collegamentoSecondario

    var boxCount: String = ""
    var fiberMeters: String = ""
    var screwsAndWallPlugs: String = ""
    var corrugatedClips: String = ""
    var whiteCorrugatedMeters: String = ""
    var blackCorrugatedMeters: String = ""

    var minituboMeters: String = ""
    var joints1212: String = ""
    var joints1214: String = ""

    var cableTies: String = ""
    var notes: String = ""
    var photos: [JobPhoto] = []

    var fiberTypeOverride: FiberType?

    var titleText: String { type.rawValue }

    var defaultFiberType: FiberType? {
        switch type {
        case .collegamentoSecondario: return .grigia12
        case .posaFibraCamPalazzo: return .nera24
        case .adduzione: return nil
        }
    }

    var effectiveFiberType: FiberType? {
        fiberTypeOverride ?? defaultFiberType
    }

    var compactSummary: String {
        switch type {
        case .collegamentoSecondario:
            return "Fibra: \(fiberMeters.isEmpty ? "-" : fiberMeters)m"
        case .posaFibraCamPalazzo:
            return "Fibra: \(fiberMeters.isEmpty ? "-" : fiberMeters)m · Minitubo: \(minituboMeters.isEmpty ? "-" : minituboMeters)m"
        case .adduzione:
            return "Minitubo: \(minituboMeters.isEmpty ? "-" : minituboMeters)m · Box: \(boxCount.isEmpty ? "-" : boxCount)"
        }
    }
}

struct DailySite: Identifiable, Codable, Equatable {
    var id = UUID()
    var siteName: String = ""
    var address: String = ""
    var pointA: String = ""
    var pointB: String = ""
    var jobs: [JobEntry] = [JobEntry()]
    var notes: String = ""

    var latitude: Double?
    var longitude: Double?

    var displayName: String {
        siteName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Cantiere senza nome" : siteName
    }

    var hasCoordinate: Bool {
        latitude != nil && longitude != nil
    }

    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct WorkReport: Identifiable, Codable, Equatable {
    var id = UUID()
    var date: Date = Date()

    var selectedTeamID: UUID?
    var teamName: String = ""
    var teamLeader: String = ""
    var teamMembers: [String] = ["", "", "", "", ""]

    var sites: [DailySite] = [DailySite()]
    var generalNotes: String = ""

    var displayTitle: String {
        let trimmed = teamName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Rapporto \(Self.dateFormatter.string(from: date))" : trimmed
    }

    var summaryText: String {
        var output = """
        RAPPORTO LAVORATIVO POSA FIBRA

        Data: \(Self.dateFormatter.string(from: date))
        Squadra: \(teamName)
        Caposquadra: \(teamLeader)
        Componenti: \(teamMembers.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.joined(separator: ", "))
        """

        for (siteIndex, site) in sites.enumerated() {
            output += """

        CANTIERE \(siteIndex + 1)
        Nome: \(site.displayName)
        Indirizzo: \(site.address)
        Punto A: \(site.pointA)
        Punto B: \(site.pointB)
        """

            for (jobIndex, job) in site.jobs.enumerated() {
                output += """
          Lavoro \(jobIndex + 1): \(job.type.rawValue)
        """

                switch job.type {
                case .collegamentoSecondario:
                    output += """
              Tipo fibra: \(job.effectiveFiberType?.rawValue ?? "")
              Metri fibra: \(job.fiberMeters)
              Box: \(job.boxCount)
              Viti e tasselli: \(job.screwsAndWallPlugs)
              Clips corrugato: \(job.corrugatedClips)
              Corrugato bianco: \(job.whiteCorrugatedMeters)
              Corrugato nero: \(job.blackCorrugatedMeters)
              Fascette: \(job.cableTies)
            """
                case .posaFibraCamPalazzo:
                    output += """
              Tipo fibra: \(job.effectiveFiberType?.rawValue ?? "")
              Metri fibra: \(job.fiberMeters)
              Metri minitubo: \(job.minituboMeters)
              Giunti 12-12: \(job.joints1212)
              Giunti 12-14: \(job.joints1214)
              Fascette: \(job.cableTies)
            """
                case .adduzione:
                    output += """
              Metri minitubo: \(job.minituboMeters)
              Giunti 12-12: \(job.joints1212)
              Giunti 12-14: \(job.joints1214)
              Box: \(job.boxCount)
              Corrugato bianco: \(job.whiteCorrugatedMeters)
              Corrugato nero: \(job.blackCorrugatedMeters)
              Clips corrugato: \(job.corrugatedClips)
              Viti e tasselli: \(job.screwsAndWallPlugs)
              Fascette: \(job.cableTies)
            """
                }

                if !job.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    output += "              Note lavoro: \(job.notes)\n"
                }
            }

            if !site.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                output += "        Note cantiere: \(site.notes)\n"
            }
        }

        if !generalNotes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            output += "\nNOTE GENERALI\n\(generalNotes)"
        }

        return output
    }

    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "it_IT")
        formatter.dateStyle = .medium
        return formatter
    }()
}
