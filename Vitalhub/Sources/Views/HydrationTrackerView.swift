import SwiftUI

struct HydrationTrackerView: View {
    @ObservedObject var healthKitManager = HealthKitManager.shared

    let dailyGoal: Double = 2500.0 // 2500 mL
    @State private var phase: CGFloat = 0.0

    var progress: Double {
        min(healthKitManager.waterIntake / dailyGoal, 1.0)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                Text("Hydration Tracker")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)

                // Water Bottle Visualization with Wave Animation
                ZStack(alignment: .bottom) {
                    // Bottle background
                    RoundedRectangle(cornerRadius: 30)
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 150, height: 300)
                        .glassEffect(cornerRadius: 30)

                    // Wave and Water Fill
                    WaveShape(phase: phase, progress: CGFloat(progress))
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.blue]),
                            startPoint: .top,
                            endPoint: .bottom
                        ))
                        .frame(width: 150, height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 30))
                        .animation(.easeInOut(duration: 0.5), value: progress)

                    // Capacity Labels
                    VStack {
                        Spacer()
                        Text("\(Int(healthKitManager.waterIntake)) mL")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .shadow(radius: 2)
                        Text("/ \(Int(dailyGoal)) mL")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.bottom, 30)
                }
                .padding(.vertical)
                .onAppear {
                    withAnimation(Animation.linear(duration: 2).repeatForever(autoreverses: false)) {
                        self.phase = .pi * 2
                    }
                }

                // Quick Action Buttons
                Text("Quick Log")
                    .font(.headline)
                    .foregroundColor(.secondary)

                HStack(spacing: 20) {
                    HydrationButton(amount: 100, icon: "drop") {
                        healthKitManager.saveWaterIntake(milliliters: 100) { _, _ in }
                    }
                    HydrationButton(amount: 250, icon: "drop.fill") {
                        healthKitManager.saveWaterIntake(milliliters: 250) { _, _ in }
                    }
                    HydrationButton(amount: 500, icon: "cup.and.saucer.fill") {
                        healthKitManager.saveWaterIntake(milliliters: 500) { _, _ in }
                    }
                }
                .padding(.horizontal)

                Spacer(minLength: 100) // Space for TabBar and Floating Button
            }
            .padding()
        }
        .background(Theme.background)
    }
}

// Custom Wave Shape for fluid animation
struct WaveShape: Shape {
    var phase: CGFloat
    var progress: CGFloat // 0.0 to 1.0

    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let fillHeight = rect.height * progress
        let startY = rect.height - fillHeight

        // If progress is very low, just draw a small flat rect or empty path
        if progress <= 0.01 {
            path.move(to: CGPoint(x: 0, y: rect.height))
            path.addLine(to: CGPoint(x: rect.width, y: rect.height))
            return path
        }

        let wavelength = rect.width
        let amplitude: CGFloat = progress < 1.0 ? 5.0 : 0.0 // Flatten when full

        path.move(to: CGPoint(x: 0, y: startY))

        for x in stride(from: 0, through: rect.width, by: 1) {
            let relativeX = x / wavelength
            let sine = sin(relativeX * .pi * 2 + phase)
            let y = startY + sine * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }

        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()

        return path
    }
}

struct HydrationButton: View {
    let amount: Double
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.blue)
                Text("+\(Int(amount))ml")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(Color.white.opacity(0.1))
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.blue.opacity(0.3), lineWidth: 1)
            )
            .glassEffect()
        }
    }
}
