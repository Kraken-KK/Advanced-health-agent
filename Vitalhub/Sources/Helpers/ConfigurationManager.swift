import Foundation

class ConfigurationManager {
    static let shared = ConfigurationManager()

    var apiKey: String {
        guard let path = Bundle.main.path(forResource: "Secrets", ofType: "plist"),
              let dict = NSDictionary(contentsOfFile: path) as? [String: Any],
              let key = dict["GEMINI_API_KEY"] as? String else {
            return "MISSING_API_KEY"
        }
        return key
    }
}
