## 2026-03-25 - Fix Denial of Service in VoiceService
**Vulnerability:** `fatalError` used when creating `SFSpeechAudioBufferRecognitionRequest` in `VoiceService.startListening()`.
**Learning:** Hard crashes (`fatalError`, `!`) in production code on predictable failure points (like Apple framework initializations failing due to memory/state issues) create Denial of Service (DoS) vulnerabilities.
**Prevention:** Avoid `fatalError` in production code. Use `throw` with a typed error or `NSError` so the application can gracefully handle the failure without crashing.
