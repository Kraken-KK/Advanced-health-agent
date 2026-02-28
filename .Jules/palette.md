## 2026-02-28 - Accessibility Labels for Icon-Only Buttons
**Learning:** In a SwiftUI native application like Vitalhub, many key interactive elements (e.g., chat button, close button, voice mode toggle) are represented purely by system icons (SF Symbols) without text. This renders them mostly unreadable to screen readers like VoiceOver, confusing users who rely on accessibility features.
**Action:** Always append the `.accessibilityLabel("Descriptive Text")` modifier to any `Button` or interactive `Image` that relies solely on an icon to convey its function.
