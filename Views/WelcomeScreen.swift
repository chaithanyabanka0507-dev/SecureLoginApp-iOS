import SwiftUI

struct WelcomeScreen: View {

    let onLogout: () -> Void

    var body: some View {
        VStack(spacing: 24) {

            Text("Welcome!")
                .font(.largeTitle)
                .fontWeight(.bold)
                .minimumScaleFactor(0.5)
                .lineLimit(2)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("welcomeText")

            Text("You have successfully logged in.")
                .font(.body)
                .foregroundColor(.secondary)

            Button(
                role: .destructive,
                action: onLogout
            ) {
                Text("Logout")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityLabel("Logout button")
            .accessibilityHint("Double tap to log out and return to login screen")

        }
        .padding()
    }
}
