## 2026-03-21 - Cache JSONEncoder/Decoder in Singletons
**Learning:** Initializing JSONEncoder and JSONDecoder in escaping closures inside long-lived singletons causes unnecessary object allocation and overhead, slowing down frequent API calls.
**Action:** Use static let for JSONEncoder and JSONDecoder in performance-critical network services to ensure lazy, thread-safe initialization and reuse.
