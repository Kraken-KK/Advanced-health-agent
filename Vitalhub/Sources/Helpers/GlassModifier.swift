import SwiftUI

struct GlassModifier: ViewModifier {
    var cornerRadius: CGFloat = Theme.cornerRadius
    var opacity: Double = 0.6

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    Color.white.opacity(0.1)
                        .blur(radius: 10)
                    Theme.glassGradient
                }
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 10)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.5),
                                Color.white.opacity(0.1)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}

extension View {
    func glassEffect(cornerRadius: CGFloat = 20, opacity: Double = 0.6) -> some View {
        self.modifier(GlassModifier(cornerRadius: cornerRadius, opacity: opacity))
    }
}
