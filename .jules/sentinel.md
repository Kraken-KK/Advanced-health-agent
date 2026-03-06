## 2024-05-20 - Hardcoded API Keys in Services

**Vulnerability:** Gemini and ElevenLabs API keys were hardcoded as plain strings directly in `AIService.swift` and `VoiceService.swift`.

**Learning:** Hardcoded secrets are easily exposed if the source code is compromised, and prevent easy key rotation across environments. Even placeholder values indicate poor security practices that might be mistakenly filled and committed. Relying on `Info.plist` without validation also risks silent failures.

**Prevention:** Always retrieve secrets securely using `Bundle.main.infoDictionary` (or environment variables in non-iOS apps) via a central `Configuration` helper. Always implement a secure failure mechanism (e.g., `guard let key = ..., !key.isEmpty else { return fail() }`) to ensure the application fails cleanly rather than attempting unauthorized requests.
