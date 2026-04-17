import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var healthKitManager = HealthKitManager.shared

    @State private var isActive = false
    @State private var timeRemaining = 300 // 5 minutes default
    @State private var timer: Timer?
    @State private var breathingTimer: Timer?
    @State private var sessionStartDate: Date?

    // Animation states
    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 0.5
    @State private var isBreathingIn = true

    // Alerts
    @State private var showAlert = false
    @State private var alertMessage = ""

    var formattedTime: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack {
                HStack {
                    Button(action: {
                        stopSession()
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.secondary)
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.6), Color.blue.opacity(0.6)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 250, height: 250)
                        .scaleEffect(scale)
                        .opacity(opacity)
                        .blur(radius: 20)
                        .animation(Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true), value: scale)

                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(scale * 0.9)
                        .animation(Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true), value: scale)

                    Text(isBreathingIn ? "Breathe In" : "Breathe Out")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .animation(.easeInOut(duration: 0.5), value: isBreathingIn)
                }
                .padding(.vertical, 40)

                Text(formattedTime)
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .padding(.bottom, 30)

                Button(action: {
                    if isActive {
                        stopSession()
                    } else {
                        startSession()
                    }
                    HapticsManager.shared.impact(style: .medium)
                }) {
                    Text(isActive ? "Stop Session" : "Start Session")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isActive ? Color.red.opacity(0.8) : Color.purple.opacity(0.8))
                        .cornerRadius(Theme.cornerRadius)
                        .shadow(color: (isActive ? Color.red : Color.purple).opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.horizontal, 40)

                Spacer()
            }
        }
        .onDisappear {
            stopSession()
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Session Saved"), message: Text(alertMessage), dismissButton: .default(Text("OK")) {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }

    private func startSession() {
        isActive = true
        sessionStartDate = Date()

        // Start animations
        scale = 1.3
        opacity = 0.8

        // Start breathing cycle timer
        breathingTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
            if isActive {
                isBreathingIn.toggle()
                HapticsManager.shared.impact(style: .light)
            }
        }

        // Start countdown timer
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                finishSession()
            }
        }
    }

    private func stopSession() {
        guard isActive else { return }

        isActive = false
        timer?.invalidate()
        timer = nil
        breathingTimer?.invalidate()
        breathingTimer = nil

        // Reset animations
        scale = 1.0
        opacity = 0.5
        isBreathingIn = true

        // Note: We don't save partial sessions for simplicity here,
        // but could calculate elapsed time if needed.
    }

    private func finishSession() {
        stopSession()
        HapticsManager.shared.notification(type: .success)

        guard let startDate = sessionStartDate else { return }
        let endDate = Date()

        healthKitManager.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
            if success {
                alertMessage = "Your 5-minute mindful session has been saved to Apple Health."
                showAlert = true
            } else {
                print("Failed to save mindful session: \(error?.localizedDescription ?? "Unknown error")")
            }
        }
    }
}
