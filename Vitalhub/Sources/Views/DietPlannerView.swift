import SwiftUI

struct DietPlannerView: View {
    @State private var dietPlan: String = "Generating your personalized diet plan..."
    @State private var isLoading = true
    @State private var hasLoaded = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("AI Diet Planner")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)

                if isLoading {
                    ProgressView("Cobby is crafting your meal plan...")
                        .padding()
                        .frame(maxWidth: .infinity)
                } else {
                    Text(dietPlan)
                        .font(.body)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(15)
                        .glassEffect()
                }

                Button("Regenerate Plan") {
                    generateDietPlan()
                }
                .padding()
                .background(Theme.glassGradient)
                .cornerRadius(10)

                Spacer()
            }
            .padding()
        }
        .onAppear {
            // ⚡ Bolt Optimization: Prevent redundant API calls on tab switch
            // TabView triggers .onAppear every time the user switches tabs.
            // Guarding the expensive operation ensures it's only executed once per session.
            if !hasLoaded {
                generateDietPlan()
            }
        }
    }

    func generateDietPlan() {
        isLoading = true
        // Mock preferences
        let goals = "Lose 2kg in 1 month"
        let preferences = "Low carb, no dairy"

        AIService.shared.generateDietPlan(goals: goals, preferences: preferences) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                self.hasLoaded = true
                switch result {
                case .success(let text):
                    self.dietPlan = text
                case .failure(let error):
                    self.dietPlan = "Failed to generate plan: \(error.localizedDescription)"
                }
            }
        }
    }
}
