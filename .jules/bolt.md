## 2026-04-07 - Prevent layout thrashing from inline random generation
**Learning:** In SwiftUI, placing inline non-deterministic functions (like `CGFloat.random()`) inside the `body` of a view that observes a highly active `@ObservedObject` causes severe layout thrashing.
**Action:** Cache randomly generated mock data in a `@State` variable during initialization to prevent unnecessary re-renders.
