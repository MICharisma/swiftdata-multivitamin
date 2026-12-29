// Feature: ModelContext
// Slot 09 — Zitoun label purge
// Teaches:
// - delete(model:where:) removes every label that matches a predicate, without fetching them first.
// - The matching labels are gone from the store as soon as delete(model:where:) returns.

import SwiftData
import SwiftUI

@Model
final class ProductLabel {
    var labelNumber: Int
    var batchCode: String
    var language: String

    init(labelNumber: Int, batchCode: String, language: String) {
        self.labelNumber = labelNumber
        self.batchCode = batchCode
        self.language = language
    }
}

enum ZitounLabels {
    static func printRun(in context: ModelContext) throws {
        // region: modelcontext-insert
        // focus: context.insert
        let sheet: [(batch: String, languages: [String])] = [
            ("ZT-311", ["Français", "العربية", "English"]),
            ("ZT-312", ["Français", "العربية"])
        ]
        var number = 1
        for (batch, languages) in sheet {
            for language in languages {
                context.insert(ProductLabel(labelNumber: number, batchCode: batch, language: language))
                number += 1
            }
        }
        try context.save()
        // endregion: modelcontext-insert
    }

    // region: modelcontext-delete-model-where
    // focus: #Predicate
    static func purge(batch pulledBatch: String, in context: ModelContext) throws {
        try context.delete(model: ProductLabel.self, where: #Predicate { $0.batchCode == pulledBatch })
    }
    // endregion: modelcontext-delete-model-where
}

struct ProductLabelScreen: View {
    var body: some View {
        LabelPurgeDesk().inMemoryStore(for: ProductLabel.self)
    }
}

private struct LabelPurgeDesk: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ProductLabel.labelNumber) private var labels: [ProductLabel]
    @State private var filed: [String]?
    @State private var failure: String?

    var body: some View {
        ScenarioChrome(
            kicker: "ModelContext · 09",
            title: "Zitoun label purge",
            situation: "On 14 October 2026 Salma's print run holds labels for the night cream and the pulled black soap, in French, Arabic, and English. The soap labels have to go before the courier to Rahba Kedima.",
            teaches: [
                "delete(model:where:) removes every label that matches a predicate, without fetching them first.",
                "The matching labels are gone from the store as soon as delete(model:where:) returns."
            ]
        ) {
            Section("Labels in the context") {
                ForEach(labels) { label in
                    LabeledContent("No. \(label.labelNumber) · \(label.batchCode)", value: label.language)
                }
            }
            Section("Filed in the store") {
                if let failure {
                    Text(failure).foregroundStyle(.red)
                } else if let filed {
                    Text(filed.isEmpty ? "No labels" : filed.joined(separator: ", "))
                } else {
                    Text("Not read yet")
                }
            }
            Section {
                Button("Print the labels") { act { try ZitounLabels.printRun(in: modelContext) } }
                    .disabled(!labels.isEmpty)
                Button("Purge the ZT-312 labels") { act { try ZitounLabels.purge(batch: "ZT-312", in: modelContext) } }
                // region: modelcontext-save
                // focus: modelContext.save
                Button("Save") { act { try modelContext.save() } }
                // endregion: modelcontext-save
            }
        }
    }

    private func act(_ step: () throws -> Void) {
        do {
            try step()
            // region: freshfetch
            // focus: freshFetch
            let order = FetchDescriptor<ProductLabel>(sortBy: [SortDescriptor(\.labelNumber)])
            filed = try modelContext.freshFetch(order).map { "\($0.labelNumber) \($0.batchCode)" }
            // endregion: freshfetch
            failure = nil
        } catch {
            failure = error.localizedDescription
        }
    }
}
