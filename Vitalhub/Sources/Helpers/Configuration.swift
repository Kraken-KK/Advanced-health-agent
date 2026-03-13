import Foundation

enum Configuration {
    enum Error: Swift.Error {
        case missingKey, invalidValue
    }

    static func value<T: LosslessStringConvertible>(for key: String) throws -> T {
        guard let object = Bundle.main.infoDictionary?[key] else {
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

    static var geminiAPIKey: String {
        do {
            return try Configuration.value(for: "GEMINI_API_KEY")
        } catch {
            return "" // Expected to fail securely where used
        }
    }

    static var elevenLabsAPIKey: String {
        do {
            return try Configuration.value(for: "ELEVENLABS_API_KEY")
        } catch {
            return "" // Expected to fail securely where used
        }
    }
}
