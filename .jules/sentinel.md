## 2026-03-29 - Prevent DoS in Speech Recognition
**Vulnerability:** The `VoiceService.startListening()` method used `fatalError` when failing to initialize `SFSpeechAudioBufferRecognitionRequest`, allowing a predictable runtime failure to crash the entire application (DoS).
**Learning:** In production Swift code, especially when integrating with system APIs like Speech Recognition that can fail predictably due to resource constraints or missing permissions, hard crashes must be strictly avoided as they represent a Denial of Service risk.
**Prevention:** Always fail securely by throwing typed errors or `NSError` when guard conditions for critical objects fail, preventing an app crash and allowing the caller to handle the error gracefully.
