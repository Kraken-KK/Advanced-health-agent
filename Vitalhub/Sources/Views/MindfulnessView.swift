import SwiftUI

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isBreathing = false
    @State private var sessionActive = false
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer? = nil
    @State private var sessionStartDate: Date? = nil
    @State private var instructionText: String = "Ready to relax?"

    // Config
    let breatheDuration: Double = 4.0 // 4 seconds in, 4 seconds out

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack {
                HStack {
                    Button(action: {
                        finishSession()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .clipShape(Circle())
                            .glassEffect(cornerRadius: 25)
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                // Breathing Animation Circle
                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathing ? 1.5 : 1.0)
                        .opacity(isBreathing ? 0.8 : 0.4)
                        .animation(.easeInOut(duration: breatheDuration).repeatForever(autoreverses: true), value: isBreathing)

                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathing ? 1.5 : 1.0)
                        .animation(.easeInOut(duration: breatheDuration).repeatForever(autoreverses: true), value: isBreathing)

                    Text(instructionText)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .transition(.opacity)
                        .animation(.easeInOut, value: instructionText)
                }

                Spacer()

                // Timer
                if sessionActive {
                    Text(timeString(time: elapsedTime))
                        .font(.system(size: 48, weight: .light, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.bottom, 40)
                }

                // Controls
                Button(action: {
                    if sessionActive {
                        finishSession()
                    } else {
                        startSession()
                    }
                }) {
                    Text(sessionActive ? "Finish" : "Start Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Theme.glassGradient)
                        .cornerRadius(15)
                        .glassEffect()
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }

    private func startSession() {
        sessionActive = true
        isBreathing = true
        sessionStartDate = Date()
        elapsedTime = 0

        updateInstruction()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if let start = sessionStartDate {
                elapsedTime = Date().timeIntervalSince(start)
                updateInstruction()
            }
        }
    }

    private func finishSession() {
        timer?.invalidate()
        timer = nil
        isBreathing = false
        sessionActive = false
        instructionText = "Saving..."

        if let start = sessionStartDate, elapsedTime > 10 { // Save if longer than 10s
            let end = Date()
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                DispatchQueue.main.async {
                    if success {
                        self.presentationMode.wrappedValue.dismiss()
                    } else {
                        self.instructionText = "Failed to save."
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            self.presentationMode.wrappedValue.dismiss()
                        }
                    }
                }
            }
        } else {
            presentationMode.wrappedValue.dismiss()
        }
    }

    private func updateInstruction() {
        // Cycle instructions based on 8 second cycle (4s in, 4s out)
        let cycleTime = Int(elapsedTime) % Int(breatheDuration * 2)
        if cycleTime < Int(breatheDuration) {
            instructionText = "Breathe In..."
        } else {
            instructionText = "Breathe Out..."
        }
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
