import SwiftUI

struct FloatingChatButton: View {
    @State private var isExpanded: Bool = false
    @State private var chatOffset: CGSize = .zero
    @State private var isBreathing: Bool = false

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
                                    .shadow(color: Color.blue.opacity(isBreathing ? 0.6 : 0.3), radius: isBreathing ? 15 : 8, x: 0, y: 5)
                                    .scaleEffect(isBreathing ? 1.05 : 1.0)
                            )
                    }
                    .accessibilityLabel("Open Cobby Chat")
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                    .offset(x: isExpanded ? 100 : 0) // Hide when chat is open
                    .onAppear {
                        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                            isBreathing.toggle()
                        }
                    }
                }
            }
        }
    }
}
