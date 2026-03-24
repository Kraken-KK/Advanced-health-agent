## 2026-03-24 - Prevent Predictable DoS via fatalError
**Vulnerability:** Found a `fatalError` call when `SFSpeechAudioBufferRecognitionRequest` creation fails in `VoiceService.swift`.
**Learning:** Using `fatalError` in production can lead to predictable Denial of Service (DoS) if triggered consistently. Error handling should fail securely.
**Prevention:** Instead of crashing the app, always use `throw` with proper `NSError` or strongly typed errors to handle recoverable failures.
