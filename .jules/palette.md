
## 2026-04-05 - Secure Keyboard Dismissal in SwiftUI Forms
**Learning:** When adding keyboard focus management to SwiftUI forms using `@FocusState` and `.onSubmit` closures, be extremely careful not to accidentally duplicate or bypass core logic (like setting an authentication flag to true) on the final submission step if the main button handles it.
**Action:** When using `.onSubmit` on the final field just to dismiss the keyboard, securely set the focus state to `nil` rather than embedding simulated actions.
