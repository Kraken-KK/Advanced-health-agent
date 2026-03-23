## $(date +%Y-%m-%d) - Adding accessibility to hidden UI views

**Learning:** When using `.offset` to visually hide views in SwiftUI, VoiceOver may still focus on them, leading to an inconsistent user experience.

**Action:** Always pair visual hiding mechanisms like `.offset` with `.accessibilityHidden()` to ensure hidden views are correctly excluded from VoiceOver.
