## 2024-03-04 - Silent Form Validations in SwiftUI

**Learning:** SwiftUI forms often contain `Button`s that silently fail (do nothing) when tapped if validation logic is purely contained within the button's action closure (e.g., using `guard`). This lack of feedback leaves users confused about why their submission failed.

**Action:** Always extract validation logic into a computed property (e.g., `isValid`) and bind it to the button's `.disabled(!isValid)` state. Crucially, pair the disabled state with a visual cue, such as altering the button's `.opacity`, so users clearly understand the form requires further input before submission.
