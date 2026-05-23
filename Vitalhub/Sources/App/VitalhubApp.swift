import SwiftUI

@main
struct VitalhubApp: App {
    // State to track authentication and onboarding
    @State private var isAuthenticated = false
    @State private var isOnboardingComplete = false

    // Services
    let healthKitManager = HealthKitManager.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if !isAuthenticated {
                    AuthenticationView(isAuthenticated: $isAuthenticated)
                        .transition(.opacity)
                } else if !isOnboardingComplete {
                    OnboardingView(isOnboardingComplete: $isOnboardingComplete)
                        .transition(.move(edge: .trailing))
                } else {
                    MainTabView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut, value: isAuthenticated)
            .animation(.easeInOut, value: isOnboardingComplete)
        }
    }
}

struct MainTabView: View {
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            TabView {
                DashboardView()
                    .tabItem {
                        Label("Today", systemImage: "square.grid.2x2.fill")
                    }

                ReportsView()
                    .tabItem {
                        Label("Reports", systemImage: "chart.bar.doc.horizontal.fill")
                    }

                GoalsView()
                    .tabItem {
                        Label("Goals", systemImage: "target")
                    }

                VitalsLoggerView()
                     .tabItem {
                         Label("Vitals", systemImage: "heart.text.square.fill")
                     }

                CalorieTrackerView()
                     .tabItem {
                         Label("Calories", systemImage: "flame.fill")
                     }

                DietPlannerView()
                    .tabItem {
                        Label("Diet", systemImage: "leaf.fill")
                    }

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gearshape.fill")
                    }

                MindfulnessView(isPresentedAsModal: false)
                    .tabItem {
                        Label("Mindful", systemImage: "aqi.medium")
                    }
            }
            .accentColor(.purple)

            // Floating Chat Button
            FloatingChatButton()
                .padding(.bottom, 60) // Adjust based on TabBar height
        }
    }
}
