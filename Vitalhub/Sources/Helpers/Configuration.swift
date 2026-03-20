import Foundation

enum Configuration {
    static var geminiAPIKey: String? {
        return Bundle.main.infoDictionary?["GEMINI_API_KEY"] as? String
    }

    static var elevenLabsAPIKey: String? {
        return Bundle.main.infoDictionary?["ELEVENLABS_API_KEY"] as? String
    }
}
