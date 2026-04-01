
## 2026-04-01 - Prevent DoS from Speech Recognition Failure
**Vulnerability:** Predictable runtime failure in `VoiceService.startListening()` using `fatalError` when `SFSpeechAudioBufferRecognitionRequest` creation fails.
**Learning:** Hard crashes (`fatalError`, `!`) in production code on predictable failures create Denial of Service (DoS) risks, especially with device-dependent services like Speech Recognition.
**Prevention:** Convert hard crashes to securely thrown typed errors or `NSError`, allowing the calling function to handle the error gracefully without crashing the app.
