// Feature: ModelContext
// Slot 03 — Tifawin roast card
// Teaches:
// - Changing pan minutes marks the context changed.
// - rollback() clears hasChanges. Check the filed minutes in a fresh context and compare the open card.

import SwiftData
import SwiftUI

@Model
final class KernelRoast {
    var roastCode: String
    var roasterName: String
    var panMinutes: Int
    var forCulinaryOil: Bool

    init(roastCode: String, roasterName: String, panMinutes: Int, forCulinaryOil: Bool) {
        self.roastCode = roastCode
        self.roasterName = roasterName
        self.panMinutes = panMinutes
        self.forCulinaryOil = forCulinaryOil
    }
}

struct KernelRoastScreen: View {
    var body: some View {
        RoastCardDesk().inMemoryStore(for: KernelRoast.self)
    }
}

private struct RoastCardDesk: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var roasts: [KernelRoast]
    @State private var filedMinutes = "—"

    var body: some View {
        ScenarioChrome(
            kicker: "ModelContext · 03",
            title: "Tifawin roast card",
            situation: "On 7 October 2026 Khadija Oubella roasts sack TF-0412 in the clay pan for culinary oil: twelve minutes. A helper nudges the card to twenty before Khadija sees it.",
            teaches: [
                "Changing pan minutes marks the context changed.",
                "rollback() clears hasChanges. Check the filed minutes in a fresh context and compare the open card."
            ]
        ) {
            if let roast = roasts.first {
                RoastFields(roast: roast)
                Section {
                    LabeledContent("On the card", value: "\(roast.panMinutes) minutes")
                    LabeledContent("hasChanges", value: String(modelContext.hasChanges))
                    LabeledContent("Filed minutes", value: filedMinutes)
                    Button("Roll back the context", role: .destructive) {
                        // region: modelcontext-rollback
                        // focus: modelContext.rollback
                        modelContext.rollback()
                        refreshFiled()
                        // endregion: modelcontext-rollback
                    }
                    Button("Keep the new minutes") {
                        keepMinutes()
                    }
                }
            } else {
                Button("File Khadija's roast") {
                    modelContext.insert(KernelRoast(roastCode: "TF-0412-R", roasterName: "Khadija Oubella", panMinutes: 12, forCulinaryOil: true))
                    keepMinutes()
                }
            }
        }
    }

    private func keepMinutes() {
        do {
            // region: modelcontext-save
            // focus: modelContext.save
            try modelContext.save()
            refreshFiled()
            // endregion: modelcontext-save
        } catch {
            filedMinutes = "Save failed · \(error.localizedDescription)"
        }
    }

    private func refreshFiled() {
        do {
            // region: freshfirst
            // focus: freshFirst
            let card = try modelContext.freshFirst(KernelRoast.self)
            filedMinutes = card.map { String($0.panMinutes) } ?? "—"
            // endregion: freshfirst
        } catch {
            filedMinutes = "Read failed · \(error.localizedDescription)"
        }
    }
}

private struct RoastFields: View {
    // region: bindable
    // focus: @Bindable
    @Bindable var roast: KernelRoast
    // endregion: bindable

    var body: some View {
        Section(roast.roastCode) {
            LabeledContent("Roaster", value: roast.roasterName)
            // region: stepper
            // focus: $roast.panMinutes
            Stepper("Pan minutes: \(roast.panMinutes)", value: $roast.panMinutes, in: 0...30)
            Toggle("For culinary oil", isOn: $roast.forCulinaryOil)
            // endregion: stepper
        }
    }
}
