## 2024-05-24 - Disabled State Opacity Pattern
**Learning:** For form submission buttons in SwiftUI, using `.disabled(!isValid)` without a visual cue leads to poor UX. Users get confused when tapping does nothing.
**Action:** Always combine `.disabled(!isValid)` with a visual cue like `.opacity(!isValid ? 0.6 : 1.0)` to clearly indicate when required fields are missing and prevent silent failures.
