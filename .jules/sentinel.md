## 2024-05-24 - Hardcoded API Keys Removed
**Vulnerability:** Gemini and ElevenLabs API keys were hardcoded in `AIService.swift` and `VoiceService.swift` respectively.
**Learning:** Hardcoded credentials can easily be extracted from the binary or inadvertently pushed to public repositories.
**Prevention:** Use a Configuration helper to read API keys dynamically from Info.plist at runtime and never hardcode secrets in source code.
