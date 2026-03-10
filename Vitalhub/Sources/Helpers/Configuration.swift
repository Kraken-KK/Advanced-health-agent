import Foundation

struct Configuration {
    static let shared = Configuration()

    private init() {}

    var geminiAPIKey: String {
        guard let key = Bundle.main.infoDictionary?["GEMINI_API_KEY"] as? String else {
            return ""
        }
        return key
    }

    var elevenLabsAPIKey: String {
        guard let key = Bundle.main.infoDictionary?["ELEVENLABS_API_KEY"] as? String else {
            return ""
        }
        return key
    }
}
