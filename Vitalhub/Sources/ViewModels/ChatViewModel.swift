import Foundation
import Combine
import SwiftUI

class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var userInput: String = ""
    @Published var isThinking: Bool = false

    private let aiService = AIService.shared
    private let voiceService = VoiceService.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        // Initial greeting
        addMessage(ChatMessage(content: "Hello! I'm Cobby, your personal health assistant. How can I help you today?", isUser: false, timestamp: Date()))
    }

    func sendMessage() {
        guard !userInput.isEmpty else { return }

        let userMessage = ChatMessage(content: userInput, isUser: true, timestamp: Date())
        addMessage(userMessage)

        let prompt = userInput
        userInput = ""
        isThinking = true

        // Gather context (mocked for now, in real app would pull from HealthKitManager)
        let context = "User Steps: \(HealthKitManager.shared.stepCount), Heart Rate: \(HealthKitManager.shared.heartRate)"

        aiService.generateResponse(prompt: prompt, context: context) { [weak self] result in
            DispatchQueue.main.async {
                self?.isThinking = false
                switch result {
                case .success(let responseText):
                    let aiMessage = ChatMessage(content: responseText, isUser: false, timestamp: Date())
                    self?.addMessage(aiMessage)
                    self?.voiceService.speak(text: responseText)
                    HapticsManager.shared.notification(type: .success)
                case .failure(let error):
                    let errorMessage = ChatMessage(content: "I'm having trouble connecting. Please try again later. (\(error.localizedDescription))", isUser: false, timestamp: Date())
                    self?.addMessage(errorMessage)
                    HapticsManager.shared.notification(type: .error)
                }
            }
        }
    }

    private func addMessage(_ message: ChatMessage) {
        messages.append(message)
    }
}
