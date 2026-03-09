import Foundation

enum Configuration {
    enum Error: Swift.Error {
        case missingKey, invalidValue
    }

    static func value<T>(for key: String) throws -> T where T: LosslessStringConvertible {
        guard let object = Bundle.main.object(forInfoDictionaryKey: key) else {
            throw Error.missingKey
        }

        switch object {
        case let value as T:
            return value
        case let string as String:
            guard let value = T(string) else { fallthrough }
            return value
        default:
            throw Error.invalidValue
        }
    }

    // MARK: - API Keys
    static var geminiAPIKey: String? {
        try? value(for: "GEMINI_API_KEY")
    }

    static var elevenLabsAPIKey: String? {
        try? value(for: "ELEVENLABS_API_KEY")
    }
}
