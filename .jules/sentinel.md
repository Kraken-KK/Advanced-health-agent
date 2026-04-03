## 2026-04-03 - Secure Gemini API Key Transmission
**Vulnerability:** The Gemini API key was being passed as a URL query parameter (`?key=API_KEY`) in `AIService.swift`.
**Learning:** Passing secrets in the URL makes them vulnerable to exposure in network logs, proxy servers, routing infrastructure, or browser history.
**Prevention:** Always use HTTP headers (like `x-goog-api-key` or `Authorization`) for passing API keys or access tokens to secure endpoints, avoiding URL exposure.
