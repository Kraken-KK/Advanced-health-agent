import SwiftUI

struct FloatingChatButton: View {
    @State private var isExpanded: Bool = false
    @State private var chatOffset: CGSize = .zero

    var body: some View {
        ZStack {
            if isExpanded {
                ChatView(isPresented: $isExpanded)
                    .transition(.move(edge: .bottom))
                    .zIndex(1)
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                            isExpanded.toggle()
                        }
                        HapticsManager.shared.impact(style: .heavy)
                    }) {
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                            .padding(20)
                            .background(
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [Color.blue, Color.purple]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .shadow(color: Color.blue.opacity(0.4), radius: 10, x: 0, y: 5)
                            )
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                    .offset(x: isExpanded ? 100 : 0) // Hide when chat is open
                    .buttonStyle(ScaledButtonStyle())
                    .accessibilityLabel("Open AI Assistant")
                    .accessibilityHidden(isExpanded)
                }
            }
        }
    }
}

struct ScaledButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
    }
}
