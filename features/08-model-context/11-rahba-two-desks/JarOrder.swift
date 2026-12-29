// Feature: ModelContext
// Slot 11 — Rahba two desks
// Teaches:
// - Two contexts on one container each hold their own copy of a saved jar order.
// - Saving in one context does not rewrite the other context's held object until that context fetches again.

import SwiftData
import SwiftUI

@Model
final class JarOrder {
    var customerName: String
    var jarName: String
    var jars: Int

    init(customerName: String, jarName: String, jars: Int) {
        self.customerName = customerName
        self.jarName = jarName
        self.jars = jars
    }
}

struct DeskReading: Equatable {
    let counterJars: Int
    let heldBackDesk: Int
    let refetchBackDesk: Int
}

enum RahbaDesks {
    static func openMorningOrder(in counter: ModelContext) throws -> PersistentIdentifier {
        let order = JarOrder(customerName: "Nadia Benjelloun", jarName: "Culinary argan oil, 250 ml", jars: 4)
        counter.insert(order)
        try counter.save()
        return order.persistentModelID
    }

    static func sellTwoFromCounter(counter: ModelContext, backDesk: ModelContext, orderID: PersistentIdentifier) throws -> DeskReading {
        // region: modelcontext-fetch
        // focus: backDesk.fetch
        let order = FetchDescriptor<JarOrder>(predicate: #Predicate { $0.persistentModelID == orderID })
        guard let counterOrder = try counter.fetch(order).first,
              let held = try backDesk.fetch(order).first else {
            throw CocoaError(.fileReadNoSuchFile)
        }
        // endregion: modelcontext-fetch
        // region: modelcontext-save
        // focus: counter.save
        counterOrder.jars -= 2
        try counter.save()
        // endregion: modelcontext-save
        // Fetching can refresh the same instance. Record the reading first.
        // region: jarorder-jars
        // focus: held.jars
        let beforeFetch = held.jars
        // endregion: jarorder-jars
        // region: modelcontext-fetch-4
        // focus: backDesk.fetch
        guard let refetch = try backDesk.fetch(order).first else {
            throw CocoaError(.fileReadNoSuchFile)
        }
        return DeskReading(counterJars: counterOrder.jars, heldBackDesk: beforeFetch, refetchBackDesk: refetch.jars)
        // endregion: modelcontext-fetch-4
    }
}

struct JarOrderScreen: View {
    var body: some View {
        TwoDesksDesk().inMemoryStore(for: JarOrder.self)
    }
}

private struct TwoDesksDesk: View {
    @Environment(\.modelContext) private var modelContext
    @State private var reading: DeskReading?
    @State private var failure: String?

    var body: some View {
        ScenarioChrome(
            kicker: "ModelContext · 11",
            title: "Rahba two desks",
            situation: "On 17 October 2026 Hamid takes Nadia Benjelloun's order for four bottles of culinary argan at the Rahba Kedima counter. His nephew at the back desk has the same order open while Hamid sells two of them.",
            teaches: [
                "Two contexts on one container each hold their own copy of a saved jar order.",
                "Saving in one context does not rewrite the other context's held object until that context fetches again."
            ]
        ) {
            if let reading {
                Section("After the sale") {
                    LabeledContent("Counter", value: "\(reading.counterJars) jars")
                    LabeledContent("Back desk, held object", value: "\(reading.heldBackDesk) jars")
                    LabeledContent("Back desk, refetch", value: "\(reading.refetchBackDesk) jars")
                }
            } else {
                Button("Sell two from the counter") {
                    do {
                        let orderID = try RahbaDesks.openMorningOrder(in: modelContext)
                        let backDesk = ModelContext(modelContext.container)
                        reading = try RahbaDesks.sellTwoFromCounter(counter: modelContext, backDesk: backDesk, orderID: orderID)
                    } catch {
                        failure = error.localizedDescription
                    }
                }
            }
            if let failure { Text(failure).foregroundStyle(.red) }
        }
    }
}
