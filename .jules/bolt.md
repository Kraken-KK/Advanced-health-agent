## 2026-04-05 - Prevent Layout Thrashing from Inline Non-Deterministic Functions in SwiftUI
**Learning:** In SwiftUI, placing inline non-deterministic functions (like `CGFloat.random()`) inside the `body` of a view that observes a highly active `@ObservedObject` causes severe layout thrashing because every update triggers recalculation of these random values.
**Action:** Cache such randomly generated mock data in a `@State` variable during initialization to prevent unnecessary re-renders.
