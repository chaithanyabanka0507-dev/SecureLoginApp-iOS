import SwiftUI

struct AuthScreen: View {

    @StateObject private var viewModel: AuthViewModel
    let onLoginSuccess: () -> Void

    // MARK: - Init

    init(
        viewModel: AuthViewModel,
        onLoginSuccess: @escaping () -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onLoginSuccess = onLoginSuccess
    }

    // MARK: - UI

    var body: some View {
        VStack(spacing: 16) {

            // Title
            Text("Login")
                .font(.largeTitle)
                .fontWeight(.bold)

            // Username
            TextField("Username", text: usernameBinding)
                .disableAutocorrection(true)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .accessibilityLabel("Username field")
                .accessibilityHint("Enter your account username")
                .accessibilityIdentifier("usernameField")

            if let error = viewModel.uiState.usernameError {
                errorText(error)
            }

            // Password
            SecureField("Password", text: passwordBinding)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .accessibilityLabel("Password field")
                .accessibilityHint("Enter your account password")
                .accessibilityIdentifier("passwordField")

            if let error = viewModel.uiState.passwordError {
                errorText(error)
            }

            // Remember Me
            Toggle("Remember me", isOn: rememberBinding)
                .toggleStyle(SwitchToggleStyle())
                .accessibilityIdentifier("rememberToggle")

            // Error Message (general)
            if let error = viewModel.uiState.errorMessage {
                errorText(error)
                    .accessibilityIdentifier("errorText")
            }

            // Login Button
            Button {
                Task { await viewModel.submitLogin() }
            } label: {
                if viewModel.uiState.isLoading {
                    ProgressView()
                } else {
                    Text("Login")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.uiState.canSubmit)
            .accessibilityLabel("Login button")
            .accessibilityHint("Double tap to log in with entered credentials")
            .accessibilityIdentifier("loginButton")

        }
        .padding()
        .onAppear {
            listenForNavigation()
            Task {
                    await viewModel.restoreSessionIfNeeded()
                }
        }
    }

    // MARK: - Bindings

    private var usernameBinding: Binding<String> {
        Binding(
            get: { viewModel.uiState.username },
            set: { viewModel.onUsernameChanged($0) }
        )
    }

    private var passwordBinding: Binding<String> {
        Binding(
            get: { viewModel.uiState.password },
            set: { viewModel.onPasswordChanged($0) }
        )
    }

    private var rememberBinding: Binding<Bool> {
        Binding(
            get: { viewModel.uiState.rememberUser },
            set: { viewModel.onRememberUserChanged($0) }
        )
    }

    // MARK: - Navigation

    private func listenForNavigation() {
        Task {
            for await _ in viewModel.navigationEvents {
                onLoginSuccess()
            }
        }
    }

    // MARK: - Helpers

    private func errorText(_ message: String) -> some View {
        Text(message)
            .foregroundColor(.red)
            .font(.footnote)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
