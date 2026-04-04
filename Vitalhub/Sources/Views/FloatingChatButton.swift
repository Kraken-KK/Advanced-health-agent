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
                    }) {
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .font(.system(size: 24))
                            .symbolEffect(.bounce, value: isExpanded)
                            .foregroundStyle(.white)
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
                    .accessibilityLabel("Open Chat")
                    .accessibilityHidden(isExpanded)
                    .sensoryFeedback(.impact(weight: .heavy), trigger: isExpanded)
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                    .offset(x: isExpanded ? 100 : 0) // Hide when chat is open
                }
            }
        }
    }
}
