## 2026-03-31 - Prevent DoS from Hard Crashes
**Vulnerability:** SFSpeechAudioBufferRecognitionRequest creation used fatalError on failure, which causes a hard crash and introduces a DoS vulnerability.
**Learning:** Hard crashes like fatalError or implicit unwraps on predictable runtime failures should be avoided in production. Fail securely by throwing typed errors or NSError.
**Prevention:** Inspect code for fatalError and implicit unwrapping of optionals that may fail predictably. Use throws and error handling to handle failures gracefully.
