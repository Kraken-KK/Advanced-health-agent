## 2026-03-22 - Hardcoded API Keys in Singletons
**Vulnerability:** Found hardcoded API keys (GEMINI_API_KEY and ELEVENLABS_API_KEY) in AIService and VoiceService singletons.
**Learning:** Storing secrets as strings in source code exposes them to version control and static analysis.
**Prevention:** Extracted API key retrieval into a Configuration helper fetching from Bundle.main.infoDictionary to enable secure injection at runtime.
