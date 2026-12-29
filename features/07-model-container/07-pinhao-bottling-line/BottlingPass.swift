// Feature: ModelContainer and ModelConfiguration
// Slot 07 — Pinhão bottling line
// Teaches:
// - A second container with the same in-memory configuration name still opens empty.
// - Only the container that saved can see the filler's pass.

import SwiftData
import SwiftUI

@Model
final class BottlingPass {
    var station: String
    var bottleCount: Int
    var stopperLot: String

    init(station: String, bottleCount: Int, stopperLot: String) {
        self.station = station
        self.bottleCount = bottleCount
        self.stopperLot = stopperLot
    }
}

enum PinhaoLine {
    static func openStation(storeName: String) throws -> ModelContainer {
        // region: modelconfiguration
        // focus: storeName
        try ModelContainer(
            for: BottlingPass.self,
            configurations: ModelConfiguration(storeName, isStoredInMemoryOnly: true)
        )
        // endregion: modelconfiguration
    }

    static func count<Model: PersistentModel>(_ type: Model.Type, in container: ModelContainer) throws -> Int {
        // region: modelcontext-fetchcount
        // focus: fetchCount
        try ModelContext(container).fetchCount(FetchDescriptor<Model>())
        // endregion: modelcontext-fetchcount
    }

    /// The filler saves one pass, then every station opens its own container and counts.
    static func runLine() throws -> [StationReading] {
        // region: modelcontext-save
        // focus: context.save
        let filler = try openStation(storeName: "pinhao-line")
        let context = ModelContext(filler)
        context.insert(BottlingPass(station: "Filler", bottleCount: 1_200, stopperLot: "RV-2603-A"))
        try context.save()
        // endregion: modelcontext-save

        // region: modelcontainer
        // focus: openStation
        let corker = try openStation(storeName: "pinhao-line")
        let labels = try openStation(storeName: "pinhao-labels")
        return try [("Filler", filler), ("Corker", corker), ("Label table", labels)].map { station, container in
            StationReading(station: station, passes: try count(BottlingPass.self, in: container))
        // endregion: modelcontainer
        }
    }
}

struct StationReading: Hashable {
    let station: String
    let passes: Int
}

struct BottlingPassScreen: View {
    @State private var counts: [StationReading] = []
    @State private var failure: String?

    var body: some View {
        ScenarioChrome(
            kicker: "ModelContainer · 07",
            title: "Pinhão bottling line",
            situation: "On 6 April 2026 Tiago Rebelo bottles the 2022 vintage at Quinta do Vale Escuro in Pinhão, using the RV-2603-A stoppers. The filler, corker, and label table each open their own container. Filler and corker both name the store pinhao-line; the label table uses pinhao-labels.",
            teaches: [
                "A second container with the same in-memory configuration name still opens empty.",
                "Only the container that saved can see the filler's pass."
            ]
        ) {
            Section("Stations") {
                ForEach(counts, id: \.station) { row in
                    LabeledContent(row.station, value: "\(row.passes) passes visible")
                }
                Button("Run the filler, then ask each station") { runLine() }
                    .disabled(!counts.isEmpty)
                if let failure { Text(failure).foregroundStyle(.red) }
            }
        }
    }

    private func runLine() {
        do { counts = try PinhaoLine.runLine() } catch { failure = error.localizedDescription }
    }
}
