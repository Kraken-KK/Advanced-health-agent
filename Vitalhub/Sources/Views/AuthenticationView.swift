import SwiftUI

struct AuthenticationView: View {
    enum Field {
        case email
        case password
    }

    @State private var email = ""
    @State private var password = ""
    @State private var isLogin = true
    @FocusState private var focusedField: Field?

    @Binding var isAuthenticated: Bool

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.3), Color.blue.opacity(0.3)]), startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 30) {
                Text("Vitalhub")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)

                Text(isLogin ? "Welcome Back" : "Create Account")
                    .font(.title2)
                    .foregroundColor(.secondary)

                VStack(spacing: 20) {
                    TextField("Email", text: $email)
                        .padding()
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(10)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .focused($focusedField, equals: .email)
                        .submitLabel(.next)
                        .onSubmit {
                            focusedField = .password
                        }

                    SecureField("Password", text: $password)
                        .padding()
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(10)
                        .textContentType(.password)
                        .focused($focusedField, equals: .password)
                        .submitLabel(isLogin ? .done : .join)
                        .onSubmit {
                            HapticsManager.shared.impact(style: .medium)
                            isAuthenticated = true
                        }
                }
                .padding(.horizontal)

                Button(action: {
                    // Simulate authentication
                    HapticsManager.shared.impact(style: .medium)
                    isAuthenticated = true
                }) {
                    Text(isLogin ? "Login" : "Sign Up")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.glassGradient)
                        .cornerRadius(Theme.cornerRadius)
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                                .stroke(Color.white.opacity(0.5), lineWidth: 1)
                        )
                }
                .buttonStyle(ScaleButtonStyle())
                .padding(.horizontal)

                Button(action: {
                    isLogin.toggle()
                    HapticsManager.shared.selectionChanged()
                }) {
                    Text(isLogin ? "Don't have an account? Sign Up" : "Already have an account? Login")
                        .foregroundColor(.primary)
                }
            }
            .padding()
            .glassEffect()
            .padding()
        }
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
