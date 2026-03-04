import SwiftUI

struct ReportsView: View {
    @State private var report: String = "Generating your personalized health report..."
    @State private var isLoading = true
    @State private var hasLoadedInitialData = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Daily Health Report")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)

                if isLoading {
                    ProgressView("Analyzing data with Cobby...")
                        .padding()
                        .frame(maxWidth: .infinity)
                } else {
                    Text(report)
                        .font(.body)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(15)
                        .glassEffect()
                }

                Spacer()
            }
            .padding()
        }
        .onAppear {
            // Performance Optimization: Prevent redundant API calls when switching tabs
            // TabView triggers .onAppear every time the tab is switched to.
            // We guard the initial data load with a state check to ensure it only runs once.
            if !hasLoadedInitialData {
                generateReport()
                hasLoadedInitialData = true
            }
        }
    }

    func generateReport() {
        // Mock data context
        let context = "Steps: 8500, Sleep: 7h 20m, Heart Rate Avg: 72bpm, Calories Burned: 2100"

        AIService.shared.generateHealthReport(data: context) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success(let text):
                    self.report = text
                case .failure(let error):
                    self.report = "Failed to generate report: \(error.localizedDescription)"
                }
            }
        }
    }
}
