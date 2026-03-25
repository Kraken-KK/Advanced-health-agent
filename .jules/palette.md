## 2026-03-25 - Accessibility Label for Dynamic Icon Buttons
**Learning:** In SwiftUI, when applying an accessibility label to a button that toggles state (like a floating chat button), using a dynamic label like `.accessibilityLabel(isExpanded ? "Close chat" : "Open chat")` ensures VoiceOver users receive accurate context on the button's current function.
**Action:** Always verify if an icon-only toggle button needs dynamic accessibility text rather than static text, and use ternary operators within `.accessibilityLabel()` when appropriate.
