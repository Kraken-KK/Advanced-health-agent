## 2026-03-20 - [Hardcoded API Keys in Service singletons]
**Vulnerability:** Hardcoded "YOUR_GEMINI_API_KEY" and "YOUR_ELEVENLABS_API_KEY" values were present directly in `AIService` and `VoiceService`.
**Learning:** Hardcoded placeholders often get accidentally committed with real keys. Moreover, failing securely (handling missing keys dynamically from Info.plist) is crucial to prevent API key exposure and crashes.
**Prevention:** Use `Configuration` helper to dynamically pull keys from `Info.plist` at runtime, and securely handle missing configuration states by failing gracefully instead of forcing hardcoded defaults.
