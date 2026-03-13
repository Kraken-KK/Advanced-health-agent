## 2024-05-24 - Hardcoded Secrets Removed
**Vulnerability:** Found hardcoded API keys for Gemini (`AIService.swift`) and ElevenLabs (`VoiceService.swift`).
**Learning:** API keys were directly embedded in source files, which is a critical security risk as they could be exposed in version control.
**Prevention:** Use `Bundle.main.infoDictionary` or configuration files to retrieve keys dynamically at runtime, ensuring secure environment-specific configurations.
