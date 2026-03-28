## 2026-03-28 - Prevent DoS from Hard Crashes on Predictable Failures
**Vulnerability:** SFSpeechAudioBufferRecognitionRequest creation used fatalError for failure, posing a DoS risk from predictable runtime audio issues.
**Learning:** Never use hard crashes (fatalError, forced unwraps) for recoverable runtime system failures (like audio/speech initialization) in production code.
**Prevention:** Always fail securely by throwing typed errors or NSError instead of crashing the app.
