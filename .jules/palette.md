## 2024-05-24 - Micro-interactions in SwiftUI

**Learning:** Tiny UI enhancements like applying subtle `ButtonStyle` transformations (scaling, opacity) during interactions and utilizing native `.symbolEffect` on SF Symbols can significantly improve the perceived quality and feel of the app at a micro-scale without altering the core design language.

**Action:** Whenever introducing new interactive components (like cards or buttons) or state-driven icons, consider injecting `ButtonStyle` implementations (e.g. `MicroBounceButtonStyle`) to provide immediate tactile feedback and `.symbolEffect` to guide the user's eye softly, avoiding hard-coded action behaviors that prevent reusability.
