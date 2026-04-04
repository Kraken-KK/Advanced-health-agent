## 2026-04-04 - Glass UI Form Disabled States
**Learning:** When using custom backgrounds like `Theme.glassGradient` for SwiftUI buttons, the standard `.disabled()` state doesn't provide enough visual feedback.
**Action:** Always combine `.disabled(!isFormValid)` with `.opacity(isFormValid ? 1.0 : 0.5)` when working with custom glass/gradient backgrounds to ensure clear UX.
