## 2026-03-26 - Cache JSONEncoder and JSONDecoder
**Learning:** In Swift, dynamically initializing JSONEncoder and JSONDecoder is expensive. This codebase creates them for every AI request. Caching them as static let variables provides a measurable performance improvement and prevents potential thread-safety and escaping closure reference issues.
**Action:** Always prefer caching JSONEncoder and JSONDecoder as static properties when they are used frequently.
