## 2024-05-17 - Removed Hardcoded API Keys
**Vulnerability:** Hardcoded API keys (GEMINI_API_KEY and ELEVENLABS_API_KEY) were present in the source code.
**Learning:** Storing secrets in source code is a critical vulnerability that can lead to credential leakage. The codebase lacked a dynamic configuration mechanism.
**Prevention:** Always retrieve API keys dynamically from environment configurations (e.g., `Bundle.main.infoDictionary` via an `Info.plist`) and fail securely if keys are absent.
