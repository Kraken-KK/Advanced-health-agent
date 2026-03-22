## 2026-03-22 - AI Micro-animations and Accessibility
**Learning:** Adding continuous native micro-animations using `.symbolEffect(.variableColor.iterative, options: .repeating)` enhances the visual appeal of AI features, but purely decorative animated icons should be marked with `.accessibilityHidden(true)` to avoid cluttering the VoiceOver experience.
**Action:** Always pair purely decorative or animated symbols alongside descriptive text with `.accessibilityHidden(true)`.
