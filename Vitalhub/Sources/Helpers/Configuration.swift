import Foundation

struct Configuration {
    enum Error: Swift.Error {
        case missingKey, invalidValue
    }

    static func value(for key: String) throws -> String {
        guard let object = Bundle.main.object(forInfoDictionaryKey: key) else {
            throw Error.missingKey
        }

        switch object {
        case let value as String:
            return value
        default:
            throw Error.invalidValue
        }
    }

    // Explicitly returning optional string to allow graceful degradation
    static var geminiAPIKey: String? {
        return try? value(for: "GEMINI_API_KEY")
    }

    static var elevenLabsAPIKey: String? {
        return try? value(for: "ELEVENLABS_API_KEY")
    }
}
