## 2026-04-08 - Prevent Layout Thrashing from Inline Non-Deterministic Functions
**Learning:** In SwiftUI, placing inline non-deterministic functions (like `CGFloat.random()`) inside the `body` of a view that observes a highly active `@ObservedObject` (like `HealthKitManager`) causes severe layout thrashing.
**Action:** Cache such randomly generated mock data in a `@State` variable during initialization to prevent unnecessary re-renders.
