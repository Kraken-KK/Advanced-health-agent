import SwiftUI
import UIKit

struct MindfulnessView: View {
    @StateObject private var viewModel = MindfulnessViewModel()

    // For saving to HealthKit when a session is completed
    @State private var showingCompletionAlert = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top, 40)

                Text(viewModel.breathingPhase)
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.8))
                    .animation(.easeInOut, value: viewModel.breathingPhase)

                Spacer()

                // Breathing Animation Circle
                ZStack {
                    Circle()
                        .stroke(LinearGradient(gradient: Gradient(colors: [.purple, .blue]), startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 8)
                        .frame(width: 200, height: 200)
                        .scaleEffect(viewModel.breathingPhase == "Breathe In" ? 1.5 : 1.0)
                        .opacity(viewModel.breathingPhase == "Breathe In" ? 0.8 : 0.5)
                        .animation(viewModel.isActive ? .easeInOut(duration: 4.0) : .default, value: viewModel.breathingPhase)

                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(viewModel.breathingPhase == "Breathe In" ? 1.5 : 1.0)
                        .animation(viewModel.isActive ? .easeInOut(duration: 4.0) : .default, value: viewModel.breathingPhase)

                    Text("\(viewModel.timeRemaining)s")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                .onChange(of: viewModel.breathingPhase) { _ in
                    if viewModel.isActive {
                        let generator = UIImpactFeedbackGenerator(style: .medium)
                        generator.impactOccurred()
                    }
                }
                .onChange(of: viewModel.isActive) { isActive in
                    if !isActive && viewModel.timeRemaining == 0, let startDate = viewModel.sessionStartTime {
                        // Session completed naturally
                        saveSession(start: startDate, end: Date())
                    }
                }

                Spacer()

                // Controls
                VStack(spacing: 20) {
                    if !viewModel.isActive {
                        HStack {
                            Text("Duration:")
                                .foregroundColor(.white)
                            Picker("Duration", selection: $viewModel.sessionDuration) {
                                Text("1 Min").tag(60)
                                Text("3 Min").tag(180)
                                Text("5 Min").tag(300)
                            }
                            .pickerStyle(SegmentedPickerStyle())
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(8)
                        }
                        .padding(.horizontal)
                    }

                    Button(action: {
                        if viewModel.isActive {
                            viewModel.stopSession()
                        } else {
                            viewModel.startSession()
                        }
                    }) {
                        Text(viewModel.isActive ? "End Session" : "Start Session")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(viewModel.isActive ? Color.red.opacity(0.8) : Color.purple)
                            .cornerRadius(Theme.cornerRadius)
                            .shadow(color: (viewModel.isActive ? Color.red : Color.purple).opacity(0.5), radius: 10, x: 0, y: 5)
                    }
                    .padding(.horizontal, 40)
                }
                .padding(.bottom, 50)
            }
        }
        .alert(isPresented: $showingCompletionAlert) {
            Alert(
                title: Text("Session Completed"),
                message: Text("Your mindful session has been saved to Apple Health."),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    private func saveSession(start: Date, end: Date) {
        HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
            if success {
                showingCompletionAlert = true
            } else {
                print("Failed to save mindful session: \(error?.localizedDescription ?? "Unknown error")")
            }
        }
    }
}

struct MindfulnessView_Previews: PreviewProvider {
    static var previews: some View {
        MindfulnessView()
    }
}
