import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isBreathing = false
    @State private var timeRemaining: Int = 300 // 5 minutes default
    @State private var timer: Timer?
    @State private var sessionActive = false
    @State private var showCompletion = false

    // Derived state for animation synchronization
    @State private var elapsedTime: TimeInterval = 0

    let totalDuration: Int = 300

    var progress: Double {
        return 1.0 - (Double(timeRemaining) / Double(totalDuration))
    }

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            // Background subtle pulses
            Circle()
                .fill(Theme.accent.opacity(0.1))
                .frame(width: 300, height: 300)
                .scaleEffect(isBreathing ? 1.5 : 1.0)
                .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: isBreathing)

            Circle()
                .fill(Theme.primary.opacity(0.15))
                .frame(width: 200, height: 200)
                .scaleEffect(isBreathing ? 1.8 : 1.0)
                .animation(.easeInOut(duration: 4).delay(0.5).repeatForever(autoreverses: true), value: isBreathing)

            VStack {
                // Header
                HStack {
                    Button(action: {
                        endSessionPrematurely()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                // Central Breathing Visual
                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 150, height: 150)
                        .shadow(color: Theme.accent.opacity(0.5), radius: isBreathing ? 30 : 10)
                        .scaleEffect(isBreathing ? 1.2 : 0.8)
                        .opacity(isBreathing ? 1.0 : 0.6)
                        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: isBreathing)

                    Text(breathingInstruction)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .animation(.easeInOut, value: breathingInstruction)
                }

                Spacer()

                // Timer and Controls
                VStack(spacing: 20) {
                    Text(timeString(from: timeRemaining))
                        .font(.system(size: 48, weight: .thin, design: .monospaced))
                        .foregroundColor(.white)

                    // Progress Bar
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.2))
                                .frame(height: 8)

                            Capsule()
                                .fill(LinearGradient(colors: [Theme.primary, Theme.accent], startPoint: .leading, endPoint: .trailing))
                                .frame(width: geometry.size.width * CGFloat(progress), height: 8)
                        }
                    }
                    .frame(height: 8)
                    .padding(.horizontal, 40)

                    Button(action: {
                        toggleSession()
                    }) {
                        Text(sessionActive ? "Pause" : (timeRemaining == totalDuration ? "Begin" : "Resume"))
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.vertical, 15)
                            .padding(.horizontal, 40)
                            .background(Theme.glassGradient)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .padding(.top, 20)
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            timer?.invalidate()
            timer = nil
        }
        .overlay(
            Group {
                if showCompletion {
                    completionOverlay
                }
            }
        )
    }

    private var breathingInstruction: String {
        guard sessionActive else { return "Ready" }
        // 8 second cycle: 4s inhale, 4s exhale
        let cycle = Int(elapsedTime) % 8
        return cycle < 4 ? "Breathe In" : "Breathe Out"
    }

    private var completionOverlay: some View {
        ZStack {
            Color.black.opacity(0.8).edgesIgnoringSafeArea(.all)

            VStack(spacing: 20) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                    .modifier(GlassModifier(cornerRadius: 30, opacity: 0.8))

                Text("Session Complete")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text("You've completed \(totalDuration / 60) mindful minutes.")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))

                Button(action: {
                    dismiss()
                }) {
                    Text("Done")
                        .font(.headline)
                        .foregroundColor(.black)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.white)
                        .cornerRadius(15)
                }
                .padding(.horizontal, 50)
                .padding(.top, 20)
            }
            .padding()
            .glassEffect()
            .padding(.horizontal, 20)
        }
    }

    private func toggleSession() {
        if sessionActive {
            pauseSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        sessionActive = true
        isBreathing = true

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            elapsedTime += 1.0
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                finishSession()
            }
        }
    }

    private func pauseSession() {
        sessionActive = false
        isBreathing = false
        timer?.invalidate()
        timer = nil
    }

    private func endSessionPrematurely() {
        pauseSession()

        // Save partial session if more than 1 minute elapsed
        let elapsed = totalDuration - timeRemaining
        if elapsed > 60 {
            HealthKitManager.shared.saveMindfulSession(duration: TimeInterval(elapsed)) { _, _ in }
        }

        dismiss()
    }

    private func finishSession() {
        pauseSession()

        HealthKitManager.shared.saveMindfulSession(duration: TimeInterval(totalDuration)) { success, error in
            DispatchQueue.main.async {
                withAnimation {
                    showCompletion = true
                }
            }
        }
    }

    private func timeString(from seconds: Int) -> String {
        let minutes = seconds / 60
        let seconds = seconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
