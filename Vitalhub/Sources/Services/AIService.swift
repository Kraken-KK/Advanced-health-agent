import Foundation

struct GeminiRequest: Codable {
    let contents: [GeminiContent]
}

struct GeminiContent: Codable {
    let role: String
    let parts: [GeminiPart]
}

struct GeminiPart: Codable {
    let text: String
}

struct GeminiResponse: Codable {
    let candidates: [GeminiCandidate]
}

struct GeminiCandidate: Codable {
    let content: GeminiContent
}

class AIService: ObservableObject {
    static let shared = AIService()

    // Replace with your actual API key handling mechanism (e.g., from a plist or environment variable)
    private var apiKey: String? {
        return Bundle.main.object(forInfoDictionaryKey: "GeminiAPIKey") as? String
    }
    private let modelName = "gemini-2.5-flash"
    private let baseURL = "https://generativelanguage.googleapis.com/v1beta/models"

    @Published var isProcessing: Bool = false

    private init() {}

    func generateResponse(prompt: String, context: String, completion: @escaping (Result<String, Error>) -> Void) {
        // 🛡️ Security enhancement: Ensure API key is present before proceeding, fail securely if not
        guard let apiKey = apiKey, !apiKey.isEmpty else {
            completion(.failure(NSError(domain: "Security Error", code: 401, userInfo: [NSLocalizedDescriptionKey: "API Key is missing from configuration."])))
            return
        }

        guard let url = URL(string: "\(baseURL)/\(modelName):generateContent?key=\(apiKey)") else {
            completion(.failure(NSError(domain: "Invalid URL", code: 0, userInfo: nil)))
            return
        }

        let systemInstruction = """
        You are Cobby, a highly advanced, autonomous AI health assistant for the app Vitalhub.
        Your goal is to provide deep, agentic insights based on user data.
        You are personified as a powerful, helpful, and professional assistant.
        You have access to the user's health context: \(context).
        Provide actionable advice, motivation, and clear explanations.
        Format your responses professionally.
        """

        let fullPrompt = "\(systemInstruction)\n\nUser: \(prompt)"

        let requestBody = GeminiRequest(contents: [
            GeminiContent(role: "user", parts: [GeminiPart(text: fullPrompt)])
        ])

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            completion(.failure(error))
            return
        }

        DispatchQueue.main.async {
            self.isProcessing = true
        }

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isProcessing = false
            }

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "No data", code: 0, userInfo: nil)))
                return
            }

            do {
                let geminiResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)
                if let text = geminiResponse.candidates.first?.content.parts.first?.text {
                    completion(.success(text))
                } else {
                    completion(.failure(NSError(domain: "No content in response", code: 0, userInfo: nil)))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

    func generateHealthReport(data: String, completion: @escaping (Result<String, Error>) -> Void) {
        let prompt = "Generate a comprehensive, professional daily health report based on the following data. Highlight trends, achievements, and areas for improvement."
        generateResponse(prompt: prompt, context: data, completion: completion)
    }

    func generateDietPlan(goals: String, preferences: String, completion: @escaping (Result<String, Error>) -> Void) {
        let prompt = "Create a personalized diet plan based on my goals: \(goals) and preferences: \(preferences)."
        generateResponse(prompt: prompt, context: "", completion: completion)
    }
}
