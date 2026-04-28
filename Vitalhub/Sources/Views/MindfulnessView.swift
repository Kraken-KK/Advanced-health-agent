import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var startDate = Date()
    @State private var sessionTimer: Timer?
    @State private var elapsedTime: TimeInterval = 0
    @State private var isFinished = false
    @State private var isSaving = false

    let sessionDuration: TimeInterval = 60 // 1 minute session

    // Dynamic state derived from modulo math
    var animationState: Double {
        // 8 second cycle (4s inhale, 4s exhale)
        let cycle = elapsedTime.truncatingRemainder(dividingBy: 8.0)
        if cycle < 4.0 {
            // Inhale phase: 0 to 1
            return cycle / 4.0
        } else {
            // Exhale phase: 1 to 0
            return 1.0 - ((cycle - 4.0) / 4.0)
        }
    }

    var breathingInstruction: String {
        let cycle = elapsedTime.truncatingRemainder(dividingBy: 8.0)
        if cycle < 4.0 {
            return "Inhale..."
        } else {
            return "Exhale..."
        }
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack {
                HStack {
                    Button(action: {
                        stopSession()
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .glassEffect()
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                if isFinished {
                    VStack(spacing: 20) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)

                        Text("Session Complete")
                            .font(.title)
                            .fontWeight(.bold)

                        Text("Your 1-minute mindfulness session has been saved to Apple Health.")
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        if isSaving {
                            ProgressView()
                                .padding()
                        } else {
                            Button("Done") {
                                dismiss()
                            }
                            .padding()
                            .background(Color.purple)
                            .foregroundColor(.white)
                            .cornerRadius(15)
                        }
                    }
                    .padding(30)
                    .glassEffect()
                    .padding()
                } else {
                    VStack(spacing: 40) {
                        Text("Mindfulness Session")
                            .font(.title)
                            .fontWeight(.bold)
                            .padding(.top)

                        Text(breathingInstruction)
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .animation(.easeInOut(duration: 0.5), value: breathingInstruction)

                        ZStack {
                            Circle()
                                .fill(Color.purple.opacity(0.2))
                                .frame(width: 250, height: 250)

                            Image(systemName: "wind")
                                .font(.system(size: 100))
                                .foregroundColor(.purple)
                        }
                        // Scale effect driven by our deterministic modulo state
                        // The base scale is 0.7, scaling up to 1.2
                        .scaleEffect(0.7 + (animationState * 0.5))
                        .animation(.linear(duration: 0.1), value: animationState)

                        Spacer()

                        let remaining = max(0, sessionDuration - elapsedTime)
                        Text("\(Int(remaining))s")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .padding()
                            .glassEffect()

                        Button("End Early") {
                            stopSession()
                            dismiss()
                        }
                        .padding()
                        .foregroundColor(.red)
                    }
                }

                Spacer()
            }
        }
        .onAppear {
            startSession()
        }
        .onDisappear {
            stopSession()
        }
    }

    private func startSession() {
        startDate = Date()
        elapsedTime = 0

        sessionTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            let now = Date()
            elapsedTime = now.timeIntervalSince(startDate)

            if elapsedTime >= sessionDuration {
                finishSession()
            }
        }
    }

    private func stopSession() {
        sessionTimer?.invalidate()
        sessionTimer = nil
    }

    private func finishSession() {
        stopSession()
        isFinished = true
        isSaving = true

        let endDate = Date()
        HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
            DispatchQueue.main.async {
                isSaving = false
                if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }
    }
}
