
# Secure Login App (iOS)

A SwiftUI-based secure login application built using **MVVM architecture** with a focus on:

- Deterministic async behavior
- Strong state management
- Lockout logic
- Offline handling
- Secure token storage
- High test coverage
- Accessibility support

---

## 📱 Features

### Core Functionality

- Username & password validation
- Lockout after **3 failed login attempts**
- Time-based lockout expiration
- Offline login prevention
- “Remember Me” functionality using Keychain
- Secure session restoration
- Navigation on successful login
- Clear and user-friendly error handling

---

### Architecture Layers

| Layer        | Responsibility |
|--------------|----------------|
| View         | SwiftUI UI rendering |
| ViewModel    | State management & business logic |
| Services     | Authentication & network state |
| Utilities    | Secure storage & time abstraction |

### Key Principles

- Single source of truth (`AuthUiState`)
- Immutable state updates
- Dependency injection via protocols
- Async/Await for asynchronous operations
- Time abstraction using `TimeProvider`
- Fully isolated unit testing
- Clean separation of concerns

---

## 🔐 Security Considerations

- No hardcoded credentials (DEBUG environment variables used)
- Secure token storage using Keychain
- Keychain configured with:
  - `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`
  - No iCloud synchronization
- Lockout state persisted securely
- Network errors do **not** increment failure count
- Environment-based demo credentials (never committed)

---

## 🧪 Testing Strategy

### Unit Tests (XCTest)

Covered scenarios:

- Validation enables/disables login button
- Successful login emits navigation event
- Login failure increments counter
- Lockout after 3 failures
- Lockout expiry using mocked time
- Offline mode prevents authentication call
- Remember me saves token
- Remember me unchecked does not save token
- Input sanitization trims whitespace
- Deterministic async behavior

### Deterministic Async

- `TimeProvider` abstraction allows simulated time travel
- `MockTimeProvider` used for lockout expiry testing
- No reliance on real timers
- No flaky async behavior

---

## ♿ Accessibility

- Accessibility identifiers for UI testing
- Accessibility labels & hints for screen readers
- Dynamic Type support
- Semantic headers for better VoiceOver navigation

---

## 🚀 How to Run

### Running the App

1. Open `SecureLoginApp.xcodeproj`
2. Select the app scheme
3. Add DEBUG environment variables:
   - `DEMO_USERNAME`
   - `DEMO_PASSWORD`
4. Run on simulator or device

---

### Running Tests

- Press `Cmd + U` to run all tests
- Unit tests and UI tests are fully isolated
- UI tests reset state before execution

---

## 🧠 Design Decisions

- Lockout duration set to 60 seconds for demo purposes
- Authentication service is mocked (no real backend)
- Token validation endpoint not implemented (can be added for production)
- No refresh token mechanism (kept minimal per assignment scope)

---

## 📌 Future Improvements

- Token validation with backend
- Refresh token implementation
- Biometric authentication (Face ID / Touch ID)
- Rate limiting feedback UI
- Coordinator pattern for scalable navigation
- Snapshot testing for UI consistency

---

## 🏁 Conclusion

This project demonstrates:

- Strong state management
- Secure handling of authentication flows
- Deterministic async testing
- Dependency isolation
- Production-level test coverage
- Clean architecture principles
