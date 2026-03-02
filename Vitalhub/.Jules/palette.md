## 2026-03-02 - Micro-Interactions on Quick Actions & Chat Button

**Learning:** Static views lacking interaction feedback can feel unresponsive. SwiftUI's `ButtonStyle` provides an elegant way to inject micro-interactions such as subtle scaling (`scaleEffect`) and opacity changes without cluttering view logic. Adding basic accessibility labels (`.accessibilityLabel()`) directly to icon-centric interactive elements ensures inclusivity.
**Action:** Always wrap interactive areas in a `Button` with a custom `ButtonStyle` to automatically manage press states with smooth spring animations. Apply `.accessibilityLabel()` strictly to any interactive component whose function isn't perfectly conveyed via text.
