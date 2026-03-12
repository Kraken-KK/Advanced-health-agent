import Foundation

enum Configuration {
    static var geminiAPIKey: String? {
        // Ensure to cast to String explicitly to prevent compilation errors and securely handle optional
        return Bundle.main.infoDictionary?["GEMINI_API_KEY"] as? String
    }

    static var elevenLabsAPIKey: String? {
        return Bundle.main.infoDictionary?["ELEVENLABS_API_KEY"] as? String
    }
}
