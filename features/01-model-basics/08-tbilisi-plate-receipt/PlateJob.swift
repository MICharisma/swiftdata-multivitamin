// Feature: @Model basics
// Slot 08 — Tbilisi plate receipt
// Teaches:
// - persistentModelID identifies the record.
// - Changing a stored property does not change that identity.

import SwiftData
import SwiftUI

@Model
final class PlateJob {
    var jobCode: String
    var plateCode: String
    var state: String
    var keeperName: String

    init(jobCode: String, plateCode: String, state: String, keeperName: String) {
        self.jobCode = jobCode
        self.plateCode = plateCode
        self.state = state
        self.keeperName = keeperName
    }
}

struct PlateJobScreen: View {
    var body: some View {
        PlateJobEditor()
            .inMemoryStore(for: PlateJob.self)
    }
}

private struct PlateJobEditor: View {
    @Environment(\.modelContext) private var modelContext
    @State private var job: PlateJob?
    // region: persistentidentifier
    // focus: PersistentIdentifier
    @State private var identityAtOpening: PersistentIdentifier?
    // endregion: persistentidentifier

    var body: some View {
        ScenarioChrome(
            kicker: "@Model basics · 08",
            title: "Tbilisi plate receipt",
            situation: "Mariam Gelashvili opens the job card that travelled in crate VR-14. She marks HV-6 received. The card's identity stays on the nail.",
            teaches: [
                "persistentModelID identifies the record.",
                "Changing a stored property does not change that identity."
            ]
        ) {
            if let job, let identityAtOpening {
                PlateJobFields(job: job, identityAtOpening: identityAtOpening)
            } else {
                Button("Receive the plate job") {
                    receiveJob()
                }
            }
        }
    }

    private func receiveJob() {
        let job = PlateJob(
            jobCode: "HV-6",
            plateCode: "HV-6",
            state: "bitten",
            keeperName: "Mariam Gelashvili"
        )
        // region: persistentmodelid
        // focus: persistentModelID
        modelContext.insert(job)
        identityAtOpening = job.persistentModelID
        self.job = job
        // endregion: persistentmodelid
    }
}

private struct PlateJobFields: View {
    @Bindable var job: PlateJob
    let identityAtOpening: PersistentIdentifier

    private var identityNow: PersistentIdentifier {
        job.persistentModelID
    }

    var body: some View {
        Section(job.jobCode) {
            LabeledContent("Keeper", value: job.keeperName)
            LabeledContent("Plate", value: job.plateCode)
            // region: picker
            // focus: $job.state
            Picker("State", selection: $job.state) {
                Text("bitten").tag("bitten")
                Text("in the Works on Paper room").tag("in the Works on Paper room")
            }
            // endregion: picker
        }

        // region: equatable
        // focus: identityNow == identityAtOpening
        Section("Identity on the nail") {
            Text(identityNow == identityAtOpening ? "The job identity is unchanged." : "The job identity changed.")
            Text(String(describing: identityNow))
        // endregion: equatable
                .font(.caption.monospaced())
                .textSelection(.enabled)
        }
    }
}
