// Feature: @Model basics
// Slot 12 — Albertina bench slip
// Teaches:
// - insert registers the instance you already hold.
// - The slip on the bench and the registered model are the same object.

import SwiftData
import SwiftUI

@Model
final class BenchSlip {
    var roomName: String
    var conservatorName: String
    var impressionMark: String
    var benchNote: String

    init(roomName: String, conservatorName: String, impressionMark: String, benchNote: String) {
        self.roomName = roomName
        self.conservatorName = conservatorName
        self.impressionMark = impressionMark
        self.benchNote = benchNote
    }
}

struct BenchSlipScreen: View {
    var body: some View {
        BenchSlipEditor()
            .inMemoryStore(for: BenchSlip.self)
    }
}

private struct BenchSlipEditor: View {
    @Environment(\.modelContext) private var modelContext
    @State private var slip: BenchSlip?

    var body: some View {
        ScenarioChrome(
            kicker: "@Model basics · 12",
            title: "Albertina bench slip",
            situation: "Elif Berger receives impression AP 2/6 at the Albertina study room. She writes the slip in her hand, then registers that same slip.",
            teaches: [
                "insert registers the instance you already hold.",
                "The slip on the bench and the registered model are the same object."
            ]
        ) {
            if let slip {
                Section(slip.roomName) {
                    LabeledContent("Conservator", value: slip.conservatorName)
                    LabeledContent("Impression", value: slip.impressionMark)
                    LabeledContent("Bench note", value: slip.benchNote)
                    // region: modelcontext-haschanges
                    // focus: modelContext.hasChanges
                    LabeledContent(
                        "Context",
                        value: modelContext.hasChanges ? "Registered, not yet saved" : "Registered"
                    )
                    // endregion: modelcontext-haschanges
                }
            } else {
                Button("Register the impression") {
                    registerImpression()
                }
            }
        }
    }

    private func registerImpression() {
        // region: benchslip
        // focus: BenchSlip(
        let slip = BenchSlip(
            roomName: "Albertina study room",
            conservatorName: "Elif Berger",
            impressionMark: "AP 2/6",
            benchNote: "Foxing check clear along the deckle"
        )
        // endregion: benchslip
        // region: modelcontext-insert
        // focus: self.slip = slip
        modelContext.insert(slip)
        self.slip = slip
        // endregion: modelcontext-insert
    }
}
