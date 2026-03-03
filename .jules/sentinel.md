## 2025-03-03 - Removed hardcoded API keys
**Vulnerability:** Gemini API key and ElevenLabs API key were stored as hardcoded string literals in source files, which exposes them upon decompiling or committing the code to source control.
**Learning:** Keys are hardcoded implicitly when generating initial project mockups.
**Prevention:** Keys should be populated within App Settings and consumed dynamically. Failing securely with a `guard let apiKey` early return ensures safety.