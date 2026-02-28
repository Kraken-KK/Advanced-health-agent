import SwiftUI

struct VoiceModeView: View {
    @Binding var isPresented: Bool
    @State private var pulseAmount: CGFloat = 1.0

    var body: some View {
        ZStack {
            // Dark futuristic background
            LinearGradient(gradient: Gradient(colors: [Color.black, Color.purple.opacity(0.4)]), startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        withAnimation {
                            isPresented = false
                        }
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.white.opacity(0.6))
                            .accessibilityLabel("Close")
                    }
                    .padding()
                }

                Spacer()

                // Visualizer
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .scaleEffect(pulseAmount)
                        .animation(Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: pulseAmount)

                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 2)
                        .frame(width: 180, height: 180)

                    Image(systemName: "waveform")
                        .font(.system(size: 80))
                        .foregroundColor(.white)
                        .accessibilityLabel("Waveform visualizer")
                }
                .onAppear {
                    pulseAmount = 1.2
                }

                Text("Cobby is listening...")
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.top, 40)

                Spacer()

                // Mock actions
                HStack(spacing: 40) {
                    Button(action: {
                        // Mute action
                    }) {
                        Image(systemName: "mic.slash.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.2)))
                            .accessibilityLabel("Mute")
                    }

                    Button(action: {
                        // End call action
                        withAnimation {
                            isPresented = false
                        }
                    }) {
                        Image(systemName: "phone.down.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding(25)
                            .background(Circle().fill(Color.red.opacity(0.8)))
                            .accessibilityLabel("End call")
                    }

                    Button(action: {
                        // Speaker action
                    }) {
                        Image(systemName: "speaker.wave.3.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.2)))
                            .accessibilityLabel("Speaker")
                    }
                }
                .padding(.bottom, 60)
            }
        }
    }
}
