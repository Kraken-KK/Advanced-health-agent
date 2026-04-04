## 2026-04-04 - Secure Gemini API Key Transmission

**Vulnerability:** The Gemini API key was being passed as a URL query parameter (`?key=\(apiKey)`) in `Vitalhub/Sources/Services/AIService.swift`.
**Learning:** Passing sensitive credentials like API keys in URL query parameters is insecure because URLs are often logged in plain text by intermediate routing infrastructure, proxies, and server access logs, leading to credential leakage.
**Prevention:** Always transmit API keys securely via HTTP headers (e.g., `x-goog-api-key`) instead of URL query parameters.
