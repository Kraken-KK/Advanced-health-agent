import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    var isPresentedAsModal: Bool = true

    @State private var isActive: Bool = false
    @State private var startDate: Date? = nil
    @State private var timeElapsed: Int = 0
    @State private var showSuccessMessage: Bool = false
    @State private var pulseState: Bool = false

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                // Header
                HStack {
                    Spacer()
                    Text("Mindfulness")
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                }
                .padding(.horizontal)
                .overlay(
                    HStack {
                        if isPresentedAsModal {
                            Button(action: {
                                dismiss()
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.gray)
                            }
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                )

                Spacer()

                // Animation & Timer Area
                ZStack {
                    // Pulsing rings
                    Circle()
                        .stroke(Color.purple.opacity(0.3), lineWidth: 2)
                        .frame(width: 250, height: 250)
                        .scaleEffect(pulseState ? 1.5 : 1.0)
                        .opacity(pulseState ? 0.0 : 1.0)

                    Circle()
                        .stroke(Color.purple.opacity(0.5), lineWidth: 2)
                        .frame(width: 250, height: 250)
                        .scaleEffect(pulseState ? 1.3 : 1.0)
                        .opacity(pulseState ? 0.0 : 1.0)

                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.8), Color.purple]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 250, height: 250)
                        .shadow(color: Color.purple.opacity(0.5), radius: 20, x: 0, y: 10)

                    VStack {
                        Text(timeString(time: timeElapsed))
                            .font(.system(size: 60, weight: .light, design: .rounded))
                            .foregroundColor(.white)

                        Text("Breathe")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.8))
                            .opacity(isActive ? 1.0 : 0.0)
                    }
                }
                .modifier(GlassModifier(cornerRadius: 150, opacity: 0.2)) // Adding a subtle glass background to the central area

                Spacer()

                // Fixed height container for success message to prevent layout shifts
                ZStack {
                    if showSuccessMessage {
                        Text("Session Saved to HealthKit!")
                            .font(.headline)
                            .foregroundColor(.green)
                            .transition(.opacity)
                    }
                }
                .frame(height: 20)

                // Controls
                Button(action: {
                    toggleSession()
                }) {
                    Text(isActive ? "End Session" : "Start Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isActive ? Color.red : Color.purple)
                        .cornerRadius(15)
                        .shadow(color: (isActive ? Color.red : Color.purple).opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.horizontal, 40)

                Spacer()
            }
            .padding(.top)
        }
        .onReceive(timer) { _ in
            if isActive, let start = startDate {
                timeElapsed = Int(Date().timeIntervalSince(start))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isActive)
        .animation(pulseState ? .easeInOut(duration: 3).repeatForever(autoreverses: false) : .easeOut(duration: 1.0), value: pulseState)
    }

    @State private var sessionEndTask: DispatchWorkItem?

    private func toggleSession() {
        if isActive {
            // Stop Session
            isActive = false
            pulseState = false

            if let start = startDate {
                let end = Date()
                HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                    if success {
                        withAnimation {
                            showSuccessMessage = true
                        }

                        // Hide success message and reset after a delay
                        sessionEndTask?.cancel()

                        let task = DispatchWorkItem {
                            withAnimation {
                                showSuccessMessage = false
                                timeElapsed = 0
                                startDate = nil
                            }
                        }
                        sessionEndTask = task
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: task)
                    } else if let error = error {
                        print("Failed to save mindful session: \(error.localizedDescription)")
                    }
                }
            }
        } else {
            // Start Session
            sessionEndTask?.cancel()
            startDate = Date()
            timeElapsed = 0
            isActive = true
            showSuccessMessage = false
            pulseState = true
        }
    }

    private func timeString(time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%02i:%02i", minutes, seconds)
    }
}

struct MindfulnessView_Previews: PreviewProvider {
    static var previews: some View {
        MindfulnessView()
    }
}
