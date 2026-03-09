
## 2024-05-21 - Prevent redundant API calls on TabView switch
**Learning:** `TabView` in SwiftUI triggers the `.onAppear` modifier of its child views every time the user switches to that tab, rather than just once upon initial creation. This can lead to redundant, expensive API calls if data fetching logic is placed directly inside `.onAppear` without any state checks to verify if the data has already been loaded.
**Action:** When placing data fetching or other expensive operations inside `.onAppear` within a `TabView` context, always guard the execution with a state check (e.g., `@State private var hasLoaded = false`) to ensure the operation only occurs once per lifecycle, rather than on every tab switch.
