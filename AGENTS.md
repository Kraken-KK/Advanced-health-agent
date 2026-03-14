# Vitalhub - Architecture & Instructions

This repository contains the source code for the **Vitalhub** iOS application, a heavily AI-powered health management and lifestyle app.

## Project Structure

The project is structured as follows within `Vitalhub/Sources/`:

-   **Models**: Contains all data models (Structs/Classes) representing the app's entities (e.g., `UserProfile`, `HealthReport`, `Goal`, `ChatMessage`).
-   **Views**: Contains all SwiftUI Views, organized by feature.
-   **ViewModels**: Contains ViewModels that manage the state and logic for the Views (MVVM pattern).
-   **Services**: Contains core services for interacting with external APIs and system frameworks (e.g., `HealthKitManager`, `AIService`, `VoiceService`).
-   **Helpers**: Contains utility classes, extensions, and design system components (e.g., `Theme`, `GlassModifier`, `AppColors`).
-   **App**: Contains the main app entry point (`VitalhubApp.swift`) and high-level app configuration.

## Key Directives

1.  **SwiftUI**: Use SwiftUI for all UI components.
2.  **MVVM**: Strictly follow the Model-View-ViewModel architectural pattern.
3.  **Dependency Injection**: Use `@EnvironmentObject` or dependency injection to pass services and shared state.
4.  **Error Handling**: Implement robust error handling, especially for network requests and HealthKit interactions.
5.  **Design**: Adhere to the "Apple Native Liquid Glass UI" style. Use the `GlassModifier` and `Theme` helpers to ensure consistency.
6.  **AI Integration**:
    -   Use `AIService` for all interactions with the Gemini API (model: `gemini-2.5-flash`).
    -   Use `VoiceService` for text-to-speech with ElevenLabs and Speech-to-Text with SFSpeechRecognizer.
    -   Ensure the AI agent ("Cobby") has context awareness (user profile, goals, health data).
7.  **Privacy**: Respect user privacy. Request HealthKit and Location permissions only when necessary and explain why.

## Build Instructions (for User)

To run this project:
1.  Open the folder in Xcode.
2.  **Add Capabilities**:
    -   **HealthKit**: In Project Settings -> Signing & Capabilities, add "HealthKit".
    -   **Background Modes**: Add "Audio, AirPlay, and Picture in Picture" for voice features.
3.  **Configure Info.plist**:
    You **MUST** add the following keys to your `Info.plist` file to request permissions, otherwise the app will crash:
    -   `NSHealthShareUsageDescription`: "We use your health data to provide personalized insights and reports."
    -   `NSHealthUpdateUsageDescription`: "We save your logged vitals and diet data to HealthKit."
    -   `NSLocationWhenInUseUsageDescription`: "We use your location to provide local recommendations."
    -   `NSMicrophoneUsageDescription`: "We use the microphone for voice conversations with Cobby."
    -   `NSSpeechRecognitionUsageDescription`: "We use speech recognition to understand your voice commands."
4.  **API Keys**:
    -   Add your **Gemini API Key** in your `Info.plist` as `GEMINI_API_KEY`.
    -   Add your **ElevenLabs API Key** in your `Info.plist` as `ELEVENLABS_API_KEY`.
5.  Build and run on a physical device (HealthKit does not fully work on the simulator without mock data).
