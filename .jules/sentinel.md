## 2026-03-26 - Predictable Runtime Failures
**Vulnerability:** In iOS/Swift development, using `fatalError` in production code for predictable failures (such as `SFSpeechAudioBufferRecognitionRequest` creation failing) creates a Denial of Service (DoS) vulnerability by hard-crashing the application.
**Learning:** Production code must handle predictable system framework failures securely, avoiding forced crashes. If an object cannot be created or instantiated, fail securely by throwing an appropriate typed error or `NSError`, which allows the calling UI to gracefully inform the user without crashing the entire app.
**Prevention:** Avoid `fatalError`, `!`, or unhandled try/catch blocks in production services. Throw an `NSError` or custom error type when resource initialization fails.
