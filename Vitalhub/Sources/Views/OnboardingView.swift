import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var name = ""
    @State private var age = ""
    @State private var height = ""
    @State private var weight = ""

    @Binding var isOnboardingComplete: Bool

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color.green.opacity(0.3), Color.blue.opacity(0.3)]), startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack {
                Spacer()

                TabView(selection: $currentPage) {
                    // Page 1: Welcome
                    VStack(spacing: 20) {
                        Text("Welcome to Vitalhub")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Text("Your AI-powered health assistant.")
                            .multilineTextAlignment(.center)
                        Image(systemName: "heart.text.square.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.pink)
                    }
                    .tag(0)

                    // Page 2: Profile
                    VStack(spacing: 20) {
                        Text("Tell us about yourself")
                            .font(.title2)

                        TextField("Name", text: $name)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(10)

                        TextField("Age", text: $age)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(10)
                            .keyboardType(.numberPad)
                    }
                    .padding()
                    .tag(1)

                    // Page 3: Measurements
                    VStack(spacing: 20) {
                        Text("Your Measurements")
                            .font(.title2)

                        TextField("Height (cm)", text: $height)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(10)
                            .keyboardType(.decimalPad)

                        TextField("Weight (kg)", text: $weight)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(10)
                            .keyboardType(.decimalPad)
                    }
                    .padding()
                    .tag(2)

                    // Page 4: Permissions
                    VStack(spacing: 20) {
                        Text("Enable Health Access")
                            .font(.title2)
                        Text("We need access to your health data to provide insights.")
                            .multilineTextAlignment(.center)
                            .padding()

                        Button("Grant Permissions") {
                            HealthKitManager.shared.requestAuthorization()
                            LocationManager().requestLocation()
                            HapticsManager.shared.notification(type: .success)
                        }
                        .padding()
                        .background(Color.blue.opacity(0.6))
                        .cornerRadius(10)
                        .foregroundColor(.white)
                    }
                    .tag(3)
                }
                .tabViewStyle(PageTabViewStyle())
                .frame(height: 400)

                Spacer()

                Button(action: {
                    if currentPage < 3 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        // Save user profile logic here
                        isOnboardingComplete = true
                        HapticsManager.shared.notification(type: .success)
                    }
                }) {
                    Text(currentPage < 3 ? "Next" : "Get Started")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.glassGradient)
                        .cornerRadius(Theme.cornerRadius)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
    }
}
