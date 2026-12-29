// Feature: ModelContext
// Slot 01 — Tamanar cracking tally
// Teaches:
// - insert puts the tally in the context, and hasChanges turns true.
// - save writes it to the store, and hasChanges turns false.

import SwiftData
import SwiftUI

@Model
final class CrackingTally {
    var crackerName: String
    var kernelKilos: Double
    var crackedOn: Date

    init(crackerName: String, kernelKilos: Double, crackedOn: Date) {
        self.crackerName = crackerName
        self.kernelKilos = kernelKilos
        self.crackedOn = crackedOn
    }
}

struct CrackingTallyScreen: View {
    var body: some View {
        CrackingTallyDesk().inMemoryStore(for: CrackingTally.self)
    }
}

private struct CrackingTallyDesk: View {
    @Environment(\.modelContext) private var modelContext
    @State private var steps: [String] = []
    @State private var failure: String?

    var body: some View {
        ScenarioChrome(
            kicker: "ModelContext · 01",
            title: "Tamanar cracking tally",
            situation: "On 5 October 2026 Fadma Aït Brahim cracks argan nuts between two stones at Coopérative Tifawin in Tamanar. By noon she has 9.5 kilos of kernels for the roaster.",
            teaches: [
                "insert puts the tally in the context, and hasChanges turns true.",
                "save writes it to the store, and hasChanges turns false."
            ]
        ) {
            Section("Context") {
                ForEach(Array(steps.enumerated()), id: \.offset) { _, step in
                    Text(step).monospaced()
                }
            }
            Section {
                Button("Insert Fadma's tally") {
                    // region: modelcontext-insert
                    // focus: modelContext.insert
                    modelContext.insert(CrackingTally(
                        crackerName: "Fadma Aït Brahim",
                        kernelKilos: 9.5,
                        crackedOn: GregorianDay.date(year: 2026, month: 10, day: 5, timeZoneIdentifier: "Africa/Casablanca")
                    ))
                    // endregion: modelcontext-insert
                    note("insert")
                }
                .disabled(!steps.isEmpty)
                Button("Save the tally") {
                    do {
                        // region: modelcontext-save
                        // focus: modelContext.save
                        try modelContext.save()
                        // endregion: modelcontext-save
                        failure = nil
                        note("save")
                    } catch {
                        failure = error.localizedDescription
                    }
                }
                .disabled(steps.count != 1)
                if let failure { Text(failure).foregroundStyle(.red) }
            }
        }
    }

    private func note(_ step: String) {
        // region: modelcontext-haschanges
        // focus: modelContext.hasChanges
        let filed: String
        do { filed = try String(modelContext.freshCount(CrackingTally.self)) }
        catch { filed = "unreadable (\(error.localizedDescription))" }
        steps.append("\(step): hasChanges \(modelContext.hasChanges), filed \(filed)")
        // endregion: modelcontext-haschanges
    }
}
