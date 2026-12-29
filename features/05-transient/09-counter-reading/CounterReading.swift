// Feature: @Transient
// Slot 09 — Counter reading
// Teaches:
// - A fetch in this context returns the same card, aside included.
// - A new context is a different card and reads the default aside.

import SwiftData
import SwiftUI

struct CounterReadingScreen: View {
    var body: some View {
        CounterReadingEditor()
            .inMemoryStore(for: BedestenCard.self)
    }
}

private struct CounterReadingEditor: View {
    @Environment(\.modelContext) private var modelContext
    @State private var storageError: String?
    // region: query
    // focus: @Query
    @Query(sort: \BedestenCard.pipeCode) private var cards: [BedestenCard]
    // endregion: query
    @State private var readings: [CounterReading] = []

    var body: some View {
        ScenarioChrome(
            kicker: "Transient · 09",
            title: "Counter reading",
            situation: "On 10 April Aylin Şahin writes that pipe EB-7 is wrapped in newspaper. She reads the open counter again, then a fresh copy of the book.",
            teaches: [
                "A fetch in this context returns the same card, aside included.",
                "A new context is a different card and reads the default aside."
            ]
        ) {
            if let storageError {
                Text(storageError).foregroundStyle(.red)
            } else if cards.isEmpty {
                Button("Open the counter card", action: open)
            } else {
                ForEach(cards) { card in
                    Section(card.pipeCode) {
                        LabeledContent("Seller", value: card.sellerName)
                        LabeledContent("Price", value: card.priceLira, format: .currency(code: "TRY"))
                        LabeledContent("Aside on this card", value: card.aside)
                    }
                }
                if readings.isEmpty {
                    Button("Read the card again") { readAgain() }
                } else {
                    ForEach(readings) { result in
                        Section(result.pipeCode) {
                            LabeledContent("This context, same object", value: result.sameObject ? "Yes" : "No")
                            LabeledContent("Aside from this context", value: result.liveAside)
                            LabeledContent("New context, same object", value: result.sameObjectAcrossContexts ? "Yes" : "No")
                            if let price = result.filedPrice {
                                LabeledContent("Filed price", value: price, format: .currency(code: "TRY"))
                            }
                            LabeledContent("Aside from a new context", value: result.filedAside)
                        }
                    }
                }
                Section {
                    Text("Kemal Aydın cuts a spare lump at Sepetçi.")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func open() {
        modelContext.insert(BedestenCard(
            pipeCode: "EB-7",
            sellerName: "Aylin Şahin",
            priceLira: 4500,
            openedOn: GregorianDay.date(year: 2026, month: 4, day: 10, timeZoneIdentifier: "Europe/Istanbul"),
            aside: "Wrapped in newspaper"
        ))
        do {
            try modelContext.save()
        } catch {
            storageError = error.localizedDescription
        }
    }

    private func readAgain() {
        do { readings = try CounterReading.compare(cards, in: modelContext) }
        catch { storageError = error.localizedDescription }
    }
}

struct CounterReading: Identifiable {
    let id: PersistentIdentifier
    let pipeCode: String
    let sameObject: Bool
    let liveAside: String
    let sameObjectAcrossContexts: Bool
    let filedPrice: Int?
    let filedAside: String

    @MainActor static func compare(_ open: [BedestenCard], in context: ModelContext) throws -> [Self] {
        // region: fetchdescriptor
        // focus: context.freshFetch
        let request = FetchDescriptor<BedestenCard>()
        let again = try context.fetch(request)
        let copies = try context.freshFetch(request)
        // endregion: fetchdescriptor
        // region: dictionary
        // focus: persistentModelID
        let byID = Dictionary(uniqueKeysWithValues: copies.map { ($0.persistentModelID, $0) })
        return open.map { card in
            let copy = byID[card.persistentModelID]
        // endregion: dictionary
            return Self(
                id: card.persistentModelID,
                pipeCode: card.pipeCode,
                // region: expression
                // focus: card === copy
                sameObject: again.contains { $0 === card },
                liveAside: card.aside,
                sameObjectAcrossContexts: card === copy,
                filedPrice: copy?.priceLira,
                filedAside: copy.map { $0.aside.isEmpty ? "Empty" : $0.aside } ?? "Missing"
                // endregion: expression
            )
        }
    }
}
