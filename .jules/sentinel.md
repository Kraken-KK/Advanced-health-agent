## 2024-05-18 - Hardcoded API Keys in Service Classes
**Vulnerability:** Found hardcoded placeholder API keys ("YOUR_GEMINI_API_KEY" and "YOUR_ELEVENLABS_API_KEY") directly in the source code of `AIService.swift` and `VoiceService.swift`. Committing real keys this way exposes them to version control and potential public leaks.
**Learning:** Configurations for external APIs were not centralized and were tightly coupled to the service implementations.
**Prevention:** Created a generic `Configuration` helper to dynamically fetch values from `Bundle.main.infoDictionary` (which reads from `Info.plist`). All future API keys and sensitive environment configurations should be accessed via this centralized helper rather than hardcoded.
