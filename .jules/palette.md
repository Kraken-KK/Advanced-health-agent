## 2024-03-24 - Initial File
**Learning:** Initial setup
**Action:** Keep learning

## 2026-03-23 - Accessibility labels for icon-only buttons and hidden elements
**Learning:** Icon-only buttons need explicit accessibility labels. Elements that are visually hidden using `.offset` need to be explicitly hidden from VoiceOver using `.accessibilityHidden` bound to the same state variable.
**Action:** Always add `.accessibilityLabel` to icon-only buttons. When using `.offset` to visually hide an element, always pair it with `.accessibilityHidden()`.
