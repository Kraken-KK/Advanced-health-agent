## 2026-03-30 - Prevent Denial of Service (DoS) from predictable runtime failures
**Vulnerability:** Hard crash (`fatalError`) in `startListening` method of `VoiceService.swift` if `SFSpeechAudioBufferRecognitionRequest` creation fails, leading to potential Denial of Service (DoS).
**Learning:** Avoid hard crashes (`fatalError`, `!`) in production code for predictable runtime failures. Fail securely by throwing typed errors or `NSError` when the enclosing function signature is marked with `throws`.
**Prevention:** Explicitly inspect the enclosing function signature (e.g., using `grep -B`) to confirm it is marked with `throws` before formulating the replacement code. Convert hard crashes to thrown errors or handle them gracefully to maintain app stability.
