import SwiftUI

struct ChatView: View {
    @Binding var isPresented: Bool
    @StateObject private var viewModel = ChatViewModel()
    @State private var text = ""
    @State private var isVoiceMode = false

    var body: some View {
        ZStack {
            // Background
            Theme.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Cobby")
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                    Button(action: {
                        withAnimation {
                            isPresented = false
                        }
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(Theme.glassGradient)

                // Messages
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                ChatBubble(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        if let lastMessage = viewModel.messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }

                // Input Area
                HStack {
                    Button(action: {
                        HapticsManager.shared.selectionChanged()
                        isVoiceMode = true
                    }) {
                        Image(systemName: "mic.fill")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                    .accessibilityLabel("Voice input")

                    TextField("Ask Cobby anything...", text: $viewModel.userInput)
                        .padding(10)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(20)
                        .foregroundColor(.primary)

                    Button(action: {
                        HapticsManager.shared.impact(style: .light)
                        viewModel.sendMessage()
                    }) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title)
                            .foregroundColor(viewModel.userInput.isEmpty ? .gray : .blue)
                            .scaleEffect(viewModel.userInput.isEmpty ? 0.9 : 1.1)
                            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: viewModel.userInput.isEmpty)
                    }
                    .disabled(viewModel.userInput.isEmpty)
                    .accessibilityLabel("Send message")
                }
                .padding()
                .background(Theme.glassGradient)
            }

            if isVoiceMode {
                VoiceModeView(isPresented: $isVoiceMode)
                    .transition(.opacity)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(radius: 20)
        .padding(.top, 40) // Status bar space
        .glassEffect()
    }
}

struct ChatBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
                Text(message.content)
                    .padding()
                    .background(Color.blue.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            } else {
                HStack(alignment: .top) {
                    Image(systemName: "brain.head.profile")
                        .foregroundColor(.purple)
                        .padding(8)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Circle())

                    Text(message.content)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(.primary)
                        .cornerRadius(16)
                }
                Spacer()
            }
        }
    }
}
