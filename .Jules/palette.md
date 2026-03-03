## $(date +%Y-%m-%d) - Tiny Micro-Interactions

**Learning:** Enhancing UI with tiny micro-interactions using native SwiftUI modifiers (`ButtonStyle`, `ViewModifier`) is an effective way to improve UX without altering the core design or structure. The addition of haptic feedback combined with subtle scaling and opacity changes creates a premium feel.

**Action:** When implementing new interactive elements, always consider extracting the interactive behavior into reusable modifiers like `MicroBounceButtonStyle` or `PulsingIconModifier` to maintain clean view code and consistent interactions across the app. Ensure that custom utility classes like `HapticsManager` are correctly referenced.
