import SwiftUI

struct SettingsView: View {
    @State private var notificationsEnabled = true
    @State private var healthKitEnabled = true
    @State private var aiVoiceEnabled = true
    @State private var themeColor = Color.blue

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Settings")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)

                // Account Section
                VStack(alignment: .leading) {
                    Text("Account")
                        .font(.headline)
                        .foregroundColor(.secondary)

                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                        VStack(alignment: .leading) {
                            Text("User Name")
                                .font(.headline)
                            Text("user@example.com")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button("Edit") {
                            // Edit profile action
                        }
                    }
                    .padding()
                    .glassEffect()
                }

                // Preferences Section
                VStack(alignment: .leading) {
                    Text("Preferences")
                        .font(.headline)
                        .foregroundColor(.secondary)

                    VStack {
                        Toggle("Notifications", isOn: $notificationsEnabled)
                        Divider()
                        Toggle("HealthKit Sync", isOn: $healthKitEnabled)
                        Divider()
                        Toggle("AI Voice Responses", isOn: $aiVoiceEnabled)
                    }
                    .padding()
                    .glassEffect()
                }

                // Appearance Section
                VStack(alignment: .leading) {
                    Text("Appearance")
                        .font(.headline)
                        .foregroundColor(.secondary)

                    HStack {
                        Text("Accent Color")
                        Spacer()
                        ColorPicker("", selection: $themeColor)
                    }
                    .padding()
                    .glassEffect()
                }

                // About Section
                VStack(alignment: .leading) {
                    Text("About")
                        .font(.headline)
                        .foregroundColor(.secondary)

                    VStack(alignment: .leading) {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text("1.0.0")
                                .foregroundColor(.secondary)
                        }
                        Divider()
                        HStack {
                            Text("Terms of Service")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        Divider()
                        HStack {
                            Text("Privacy Policy")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .glassEffect()
                }

                Button("Log Out") {
                    // Log out action
                }
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(10)
                .padding(.top)

                Spacer()
            }
            .padding()
        }
    }
}
