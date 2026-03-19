
## 2024-05-28 - Caching JSONEncoder and JSONDecoder in Swift
**Learning:** Creating new instances of `JSONEncoder` and `JSONDecoder` on every API request is computationally expensive in Swift and can lead to performance bottlenecks in frequently called services (like `AIService`).
**Action:** Always cache these objects using `static let` in singletons or long-lived classes to ensure thread-safe, lazy initialization and avoid unnecessary overhead.
