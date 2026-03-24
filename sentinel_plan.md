1. **Fix `fatalError` in `VoiceService.swift`**: Replace the `fatalError` on line 123 of `Vitalhub/Sources/Services/VoiceService.swift` with a securely thrown error to prevent a predictable Denial of Service (DoS) crash in production.
2. **Verify changes in `VoiceService.swift`**: Check that the `fatalError` has been replaced with `throw NSError(...)` using `cat Vitalhub/Sources/Services/VoiceService.swift`.
3. **Journal Security Learning**: Add an entry to `.jules/sentinel.md` documenting the DoS vulnerability caused by `fatalError` and the importance of failing securely.
4. **Verify Journal Entry**: Check that `.jules/sentinel.md` was created/updated correctly using `cat .jules/sentinel.md`.
5. **Run all relevant tests (unit, integration, etc.) to ensure the changes are correct and have not introduced regressions**: Perform logical code review as automated tests are not available.
6. **Complete pre-commit steps**: Complete pre-commit steps to ensure proper testing, verification, review, and reflection are done.
