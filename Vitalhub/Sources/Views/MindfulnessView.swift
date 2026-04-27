import SwiftUI

struct MindfulnessView: View {
    @EnvironmentObject var healthKitManager: HealthKitManager

    @State private var isBreathing = false
    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 0.5
    @State private var sessionActive = false
    @State private var timeRemaining = 60
    @State private var totalTime = 60
    @State private var timer: Timer? = nil
    @State private var startDate: Date? = nil
    @State private var animationSequenceID = UUID()
    @State private var showingCompletion = false

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.edgesIgnoringSafeArea(.all)

                VStack(spacing: 40) {
                    Text("Mindfulness")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Spacer()

                    // Premium Breathing Animation
                    ZStack {
                        Circle()
                            .fill(Theme.glassGradient)
                            .frame(width: 250, height: 250)
                            .scaleEffect(scale)
                            .opacity(opacity)
                            .blur(radius: isBreathing ? 5 : 20)
                            .animation(.easeInOut(duration: 4.0), value: scale)
                            .animation(.easeInOut(duration: 4.0), value: opacity)

                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                            .frame(width: 260, height: 260)
                            .scaleEffect(scale * 1.05)
                            .opacity(opacity - 0.2)
                            .animation(.easeInOut(duration: 4.0).delay(0.2), value: scale)

                        Text(sessionActive ? (isBreathing ? "Breathe In" : "Breathe Out") : "Ready")
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .animation(.easeInOut, value: isBreathing)
                    }
                    .frame(height: 300)

                    Spacer()

                    // Controls
                    VStack(spacing: 20) {
                        Text(timeString(from: timeRemaining))
                            .font(.system(size: 48, weight: .light, design: .monospaced))
                            .foregroundColor(.white)
                            .modifier(GlassModifier())

                        if !sessionActive {
                            HStack(spacing: 30) {
                                Button(action: { totalTime = 60; timeRemaining = 60 }) {
                                    Text("1 Min")
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                        .background(totalTime == 60 ? Theme.accent : Color.clear)
                                        .foregroundColor(.white)
                                        .cornerRadius(Theme.cornerRadius)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                        )
                                }

                                Button(action: { totalTime = 300; timeRemaining = 300 }) {
                                    Text("5 Min")
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                        .background(totalTime == 300 ? Theme.accent : Color.clear)
                                        .foregroundColor(.white)
                                        .cornerRadius(Theme.cornerRadius)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                        )
                                }
                            }
                        }

                        Button(action: toggleSession) {
                            Text(sessionActive ? "End Session" : "Start Breathing")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .modifier(GlassModifier())
                        }
                    }
                    .padding(.horizontal, Theme.padding)
                    .padding(.bottom, 40)
                }
            }
            .onDisappear {
                stopSession()
            }
            .alert(isPresented: $showingCompletion) {
                Alert(
                    title: Text("Session Complete"),
                    message: Text("Your mindful minutes have been saved to HealthKit."),
                    dismissButton: .default(Text("Done"))
                )
            }
        }
    }

    private func toggleSession() {
        if sessionActive {
            stopSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        sessionActive = true
        startDate = Date()
        timeRemaining = totalTime

        // Haptic feedback
        HapticsManager.shared.impact(style: .medium)

        // Start animation loop
        startBreathingCycle()

        // Start timer
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            guard let start = startDate else { return }
            let elapsed = Int(Date().timeIntervalSince(start))

            if elapsed < totalTime {
                timeRemaining = totalTime - elapsed
            } else {
                completeSession()
            }
        }
    }

    private func stopSession() {
        sessionActive = false
        timer?.invalidate()
        timer = nil
        startDate = nil

        // Reset animations
        animationSequenceID = UUID() // invalidate pending animations
        withAnimation(.easeInOut(duration: 1.0)) {
            scale = 1.0
            opacity = 0.5
            isBreathing = false
        }
    }

    private func completeSession() {
        guard let start = startDate else { return }
        let end = Date()

        stopSession()

        // Save to HealthKit
        healthKitManager.saveMindfulSession(startDate: start, endDate: end) { success, error in
            if success {
                showingCompletion = true
                HapticsManager.shared.notification(type: .success)
            } else {
                HapticsManager.shared.notification(type: .error)
            }
        }
    }

    private func startBreathingCycle() {
        guard sessionActive else { return }

        let currentID = animationSequenceID

        // Breathe In
        withAnimation(.easeInOut(duration: 4.0)) {
            isBreathing = true
            scale = 1.5
            opacity = 0.8
        }

        // Breathe Out
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            guard sessionActive, self.animationSequenceID == currentID else { return }

            withAnimation(.easeInOut(duration: 4.0)) {
                isBreathing = false
                scale = 1.0
                opacity = 0.5
            }

            // Loop
            DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                guard sessionActive, self.animationSequenceID == currentID else { return }
                startBreathingCycle()
            }
        }
    }

    private func timeString(from totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
