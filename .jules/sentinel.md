## 2026-02-28 - [Remove Hardcoded Secrets]
**Vulnerability:** API keys for Gemini and ElevenLabs were hardcoded as placeholder strings in `AIService.swift` and `VoiceService.swift`.
**Learning:** Hardcoding secrets is a critical security vulnerability as it risks exposing sensitive API keys if the codebase is shared or compromised. Even placeholder strings indicate a lack of proper secret management infrastructure.
**Prevention:** Always retrieve API keys and sensitive configuration from environment variables via `ProcessInfo.processInfo.environment` or other secure mechanisms, never hardcode them in source files.
