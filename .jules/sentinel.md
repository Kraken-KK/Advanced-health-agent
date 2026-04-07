## 2026-04-07 - Secure API Key Transmission for Gemini API
**Vulnerability:** The Gemini API key was being transmitted as a query parameter in the URL (`?key=YOUR_API_KEY`) within `AIService.swift`.
**Learning:** Passing sensitive information like API keys in URL query parameters is insecure because URLs are often logged by servers, proxies, and can be exposed in browser history or referrer headers, leading to potential credential leakage.
**Prevention:** Always transmit sensitive API keys using secure HTTP headers (e.g., `x-goog-api-key` for Google APIs) rather than query parameters. Ensure that sensitive data is sent in the body or headers over a secure HTTPS connection.
