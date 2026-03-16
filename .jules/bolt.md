## 2024-05-24 - JSONEncoder/Decoder Caching in Singletons
**Learning:** `JSONEncoder` and `JSONDecoder` are expensive to initialize. Creating them locally within frequently called methods (like network request wrappers) inside a singleton causes unnecessary overhead.
**Action:** Use `static let` inside singletons for caching expensive-to-initialize objects like `JSONEncoder` and `JSONDecoder` to ensure thread-safe, lazy initialization and prevent reference issues in escaping closures.
