import SwiftUI

struct PulsingIconModifier: ViewModifier {
    @State private var isPulsing = false
    var color: Color

    func body(content: Content) -> some View {
        content
            .background(
                Circle()
                    .fill(color)
                    .scaleEffect(isPulsing ? 1.5 : 1.0)
                    .opacity(isPulsing ? 0.0 : 0.4)
            )
            .onAppear {
                withAnimation(Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: false)) {
                    isPulsing = true
                }
            }
    }
}

extension View {
    func pulsingGlow(color: Color) -> some View {
        self.modifier(PulsingIconModifier(color: color))
    }
}
