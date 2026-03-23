## 2026-03-23 - Prevent Denial of Service via fatalError in Services
**Vulnerability:** Use of `fatalError` in `VoiceService.startListening()` when `SFSpeechAudioBufferRecognitionRequest` creation fails. This could cause the entire app to crash (Denial of Service) during a predictable runtime path.
**Learning:** Hard crashes (`fatalError`, `!`) in production code are significant reliability and security risks, leading to poor user experience and potential DoS. Any failure that can be predicted (like system resource allocation) must be caught and handled gracefully.
**Prevention:** Fail securely by throwing typed errors or `NSError` instead of using `fatalError`, allowing the caller to handle the failure state without crashing the app.
