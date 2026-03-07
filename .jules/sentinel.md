## 2024-05-24 - Hardcoded API Keys in Service Classes
**Vulnerability:** API keys (Gemini and ElevenLabs) were hardcoded directly as string literals inside `AIService.swift` and `VoiceService.swift`.
**Learning:** Hardcoding secrets exposes them to anyone with access to the source code or binary. The application failed to use a secure, environment-agnostic approach for secrets injection.
**Prevention:** Implement a centralized configuration manager (e.g., `Configuration.swift`) that retrieves secrets dynamically from `Bundle.main.infoDictionary` or environment variables, and ensure service classes fail securely when keys are missing.
