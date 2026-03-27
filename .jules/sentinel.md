## 2026-03-27 - Secure Error Handling over Hard Crashes
**Vulnerability:** A hard crash (`fatalError`) was used when failing to create a speech recognition request, causing a local Denial of Service (DoS) in production.
**Learning:** Failing predictably via typed errors or `NSError` prevents application termination on expected runtime failures.
**Prevention:** Avoid `fatalError` or force unwrap (`!`) in production code; always throw an error or handle it gracefully.
