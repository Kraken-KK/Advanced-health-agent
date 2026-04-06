## 2026-04-06 - API Key Leakage via URL Query Parameters
**Vulnerability:** API keys for external services (like Gemini) were being passed in URL query strings (e.g., `?key=...`).
**Learning:** URL query parameters are often logged in plaintext by network routing infrastructure (proxies, load balancers, server access logs), leading to inadvertent credential leakage.
**Prevention:** Always transmit sensitive credentials, such as API keys, via secure HTTP headers (e.g., `x-goog-api-key`, `Authorization`, or custom service headers) rather than embedding them directly in request URLs.
