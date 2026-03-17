## 2024-05-24 - Cache JSONEncoder and JSONDecoder in Singletons
**Learning:** Instantiating `JSONEncoder` and `JSONDecoder` repeatedly in Swift is an expensive operation. When used in performance-critical code within singletons, this can cause unnecessary overhead and potential reference issues in escaping closures.
**Action:** Always use `static let` for caching expensive-to-initialize objects like `JSONEncoder` and `JSONDecoder` in singletons to ensure thread-safe, lazy initialization.
