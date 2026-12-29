# ModelContext · 03 · Tifawin roast card

On 7 October 2026 Khadija Oubella roasts sack TF-0412 for twelve minutes; a helper nudges the card to twenty.

**What it teaches**

- Changing pan minutes marks the context changed.
- rollback() clears hasChanges. Check the filed minutes in a fresh context and compare the open card.

**Files**

| File | Role |
| --- | --- |
| [`KernelRoast.swift`](KernelRoast.swift) | The model and its SwiftUI screen |

**Try it**

Open Tifawin roast card. File the roast, nudge the minutes, then roll back. The filed minutes stay at 12. Compare the open card with that independent reading.

`swift test` locks the lesson in `rollbackClearsChangesAndPreservesFiledMinutes`.
