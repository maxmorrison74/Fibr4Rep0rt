import SwiftUI

struct JobEditorView: View {
    @Binding var job: JobEntry

    var body: some View {
        Form {
            Section("Tipo di lavoro") {
                Picker("Tipo", selection: $job.type) {
                    ForEach(JobType.allCases) { type in
                        VStack(alignment: .leading) {
                            Text(type.rawValue)
                            Text(type.shortDescription)
                        }
                        .tag(type)
                    }
                }
                .pickerStyle(.navigationLink)
            }

            FiberTypeOverrideView(defaultFiber: job.defaultFiberType, selectedFiber: $job.fiberTypeOverride)

            switch job.type {
            case .collegamentoSecondario:
                Section("Materiali / dati richiesti") {
                    NumericTextField(title: "Box", text: $job.boxCount)
                    NumericTextField(title: "Metri fibra", text: $job.fiberMeters)
                    NumericTextField(title: "Viti e tasselli", text: $job.screwsAndWallPlugs)
                    NumericTextField(title: "Clips corrugato", text: $job.corrugatedClips)
                    NumericTextField(title: "Metri corrugato bianco", text: $job.whiteCorrugatedMeters)
                    NumericTextField(title: "Metri corrugato nero", text: $job.blackCorrugatedMeters)
                    NumericTextField(title: "Fascette", text: $job.cableTies)
                }
            case .posaFibraCamPalazzo:
                Section("Materiali / dati richiesti") {
                    NumericTextField(title: "Metri fibra", text: $job.fiberMeters)
                    NumericTextField(title: "Metri minitubo", text: $job.minituboMeters)
                    NumericTextField(title: "Giunti 12-12", text: $job.joints1212)
                    NumericTextField(title: "Giunti 12-14", text: $job.joints1214)
                    NumericTextField(title: "Fascette", text: $job.cableTies)
                }
            case .adduzione:
                Section("Materiali / dati richiesti") {
                    NumericTextField(title: "Metri minitubo", text: $job.minituboMeters)
                    NumericTextField(title: "Giunti 12-12", text: $job.joints1212)
                    NumericTextField(title: "Giunti 12-14", text: $job.joints1214)
                    NumericTextField(title: "Box", text: $job.boxCount)
                    NumericTextField(title: "Metri corrugato bianco", text: $job.whiteCorrugatedMeters)
                    NumericTextField(title: "Metri corrugato nero", text: $job.blackCorrugatedMeters)
                    NumericTextField(title: "Clips corrugato", text: $job.corrugatedClips)
                    NumericTextField(title: "Viti e tasselli", text: $job.screwsAndWallPlugs)
                    NumericTextField(title: "Fascette", text: $job.cableTies)
                }
            }

            Section("Foto") {
                JobPhotosView(job: $job)
            }

            Section("Note lavoro") {
                TextEditor(text: $job.notes).frame(minHeight: 100)
            }
        }
        .navigationTitle("Lavoro")
        .navigationBarTitleDisplayMode(.inline)
    }
}
