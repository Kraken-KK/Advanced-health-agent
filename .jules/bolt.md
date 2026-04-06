## 2026-04-06 - Prevent Layout Thrashing in DashboardView
**Learning:** Placing inline non-deterministic functions (like `CGFloat.random()`) inside the `body` of a view that observes a highly active `@ObservedObject` causes severe layout thrashing.
**Action:** Cache such randomly generated mock data in a `@State` variable during initialization to prevent unnecessary re-renders.
