## 2024-05-30 - Fix hardcoded API keys
**Vulnerability:** Hardcoded API keys ("YOUR_GEMINI_API_KEY", "YOUR_ELEVENLABS_API_KEY") for Gemini and ElevenLabs were found in the source code of `AIService.swift` and `VoiceService.swift`. Committing these to version control could expose sensitive credentials.
**Learning:** Hardcoding secrets directly into swift files leaves them completely exposed in git history and easily decompiled binary resources.
**Prevention:** Always retrieve API keys dynamically using `Bundle.main.object(forInfoDictionaryKey:)` where the plist or environment configuration provides them at build/runtime. Always ensure secure error handling by using early returns or error closures when keys are missing.
