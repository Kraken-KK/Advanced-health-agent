import Foundation

struct Configuration {
    static var geminiAPIKey: String? {
        // Fallback or explicit check from Info.plist
        Bundle.main.infoDictionary?["GEMINI_API_KEY"] as? String
    }

    static var elevenLabsAPIKey: String? {
        Bundle.main.infoDictionary?["ELEVENLABS_API_KEY"] as? String
    }
}
