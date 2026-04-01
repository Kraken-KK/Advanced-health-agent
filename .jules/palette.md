## 2026-04-01 - Dynamic Accessibility for Hidden Buttons
**Learning:** When visually hiding a toggle button (e.g. FloatingChatButton) via `.offset` and the expanded view has its own close button, we should apply `.accessibilityHidden(isExpanded)` rather than keeping it accessible with a dynamic label.
**Action:** Apply `.accessibilityHidden(isExpanded)` to buttons that are pushed off-screen. Apply `.submitLabel` and `.onSubmit` to TextFields for better keyboard UX.
