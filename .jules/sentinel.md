## 2026-04-02 - Prevent API Key Leakage via Query Strings
**Vulnerability:** Gemini API key was passed in the URL query string (`?key=...`), exposing it to network logs, error messages, and proxies.
**Learning:** Passing credentials in URLs is a critical security risk. HTTP headers provide a more secure transmission method.
**Prevention:** Always use HTTP headers (e.g., `x-goog-api-key` or `Authorization: Bearer`) for API keys and tokens instead of URL query parameters.
