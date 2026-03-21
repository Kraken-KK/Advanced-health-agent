import Foundation

enum Configuration {
    static var geminiAPIKey: String {
        guard let key = Bundle.main.infoDictionary?["GEMINI_API_KEY"] as? String else {
            print("WARNING: GEMINI_API_KEY not found in Info.plist")
            return ""
        }
        return key
    }

    static var elevenLabsAPIKey: String {
        guard let key = Bundle.main.infoDictionary?["ELEVENLABS_API_KEY"] as? String else {
            print("WARNING: ELEVENLABS_API_KEY not found in Info.plist")
            return ""
        }
        return key
    }
}
