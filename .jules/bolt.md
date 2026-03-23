## 2026-03-23 - Cached JSONEncoder and JSONDecoder in Swift Singletons
**Learning:** Instantiating `JSONEncoder` and `JSONDecoder` inside frequently called methods (like API request generation) is a known performance anti-pattern in Swift. These objects are expensive to initialize.
**Action:** When working in Swift singletons or services that repeatedly encode/decode JSON, use `static let` to cache shared, thread-safe instances of `JSONEncoder` and `JSONDecoder`. This reduces memory allocation and instantiation overhead.
