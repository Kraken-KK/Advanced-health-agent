## 2024-05-24 - Hardcoded API Key Removal
**Vulnerability:** Found a hardcoded Gemini API key placeholder in `AIService.swift`.
**Learning:** Even placeholder strings like `"YOUR_GEMINI_API_KEY"` can accidentally be committed with real values if developers aren't careful.
**Prevention:** Moved the key retrieval to `ProcessInfo.processInfo.environment`, enforcing the use of environment variables (or scheme settings in Xcode) to inject secrets at runtime. Added a check to fail gracefully if the key is missing.
