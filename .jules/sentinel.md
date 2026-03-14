## 2024-05-24 - API Key Management
**Vulnerability:** Hardcoded "YOUR_GEMINI_API_KEY" and "YOUR_ELEVENLABS_API_KEY" stubs and instructions promoting hardcoded strings in code.
**Learning:** Hardcoded API keys (even stubs) present a high risk for accidental commits of real credentials. Project instructions were actively encouraging this anti-pattern.
**Prevention:** Implemented a centralized `Configuration` enum using `Bundle.main.infoDictionary` for dynamic retrieval, and updated developer instructions in `AGENTS.md` to leverage `Info.plist` safely.
