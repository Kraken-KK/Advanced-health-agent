import SwiftUI

struct MindfulnessView: View {
    @State private var isBreathing = false
    @State private var phase = BreathingPhase.idle
    @State private var timeRemaining = 60
    @State private var timer: Timer?

    enum BreathingPhase: String {
        case idle = "Ready to relax?"
        case inhale = "Breathe In..."
        case hold = "Hold..."
        case exhale = "Breathe Out..."
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                // Header
                HStack {
                    Text("Mindfulness")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.primary)
                    Spacer()
                    Image(systemName: "wind")
                        .font(.largeTitle)
                        .foregroundColor(Theme.accent)
                        .symbolEffect(.pulse, options: .repeating, value: isBreathing)
                }
                .padding(.horizontal)

                Spacer()

                // Breathing Animation Circle
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 250, height: 250)
                        .scaleEffect(isBreathing ? (phase == .inhale || phase == .hold ? 1.2 : 0.8) : 1.0)
                        .animation(.easeInOut(duration: phase == .inhale ? 4.0 : (phase == .exhale ? 4.0 : 2.0)), value: phase)

                    // Inner Circle
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .overlay(
                            Circle()
                                .stroke(Theme.accent.opacity(0.8), lineWidth: 2)
                        )
                        .modifier(GlassModifier())
                        .scaleEffect(isBreathing ? (phase == .inhale || phase == .hold ? 1.5 : 0.7) : 1.0)
                        .animation(.easeInOut(duration: phase == .inhale ? 4.0 : (phase == .exhale ? 4.0 : 2.0)), value: phase)

                    // Instruction Text
                    Text(phase.rawValue)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.primary)
                        .multilineTextAlignment(.center)
                        .contentTransition(.opacity)
                }
                .sensoryFeedback(.increase, trigger: phase == .inhale)
                .sensoryFeedback(.decrease, trigger: phase == .exhale)

                Spacer()

                // Timer and Controls
                VStack(spacing: 20) {
                    if isBreathing {
                        Text("\(timeRemaining)s remaining")
                            .font(.headline)
                            .foregroundColor(AppColors.textSecondary)
                    }

                    Button(action: toggleBreathing) {
                        Text(isBreathing ? "Stop Session" : "Start 1 Min Session")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isBreathing ? Color.red.opacity(0.8) : Theme.accent)
                            .cornerRadius(Theme.cornerRadius)
                    }
                    .padding(.horizontal, 40)
                    .sensoryFeedback(.impact(weight: .medium), trigger: isBreathing)
                }
                .padding(.bottom, 40)
            }
        }
        .onDisappear {
            stopSession()
        }
    }

    private func toggleBreathing() {
        if isBreathing {
            stopSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        isBreathing = true
        timeRemaining = 60
        startBreathingCycle()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                stopSession()
            }
        }
    }

    private func stopSession() {
        isBreathing = false
        phase = .idle
        timer?.invalidate()
        timer = nil
    }

    private func startBreathingCycle() {
        guard isBreathing else { return }

        // Inhale (4s)
        phase = .inhale
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            guard self.isBreathing else { return }

            // Hold (2s)
            self.phase = .hold
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                guard self.isBreathing else { return }

                // Exhale (4s)
                self.phase = .exhale
                DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                    if self.isBreathing {
                        self.startBreathingCycle()
                    }
                }
            }
        }
    }
}

#Preview {
    MindfulnessView()
}
