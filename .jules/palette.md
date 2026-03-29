## 2026-03-29 - Dynamic Accessibility Labels for Toggle Buttons
**Learning:** Icon-only buttons that toggle state (like the floating chat button) require dynamic accessibility labels (e.g., `isExpanded ? "Close Chat" : "Open Chat"`) so VoiceOver users get accurate context.
**Action:** Always use a ternary operator to dynamically update the accessibility label of toggle buttons based on their current state.
