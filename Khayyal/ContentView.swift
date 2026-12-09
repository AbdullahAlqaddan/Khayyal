import SwiftUI

struct ContentView: View {
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    @AppStorage("userName") var userName: String = ""

    var body: some View {
        Group {
            // SECURITY (SR-09): the UserDefaults flag alone is not trusted;
            // a valid Keychain session is also required.
            if isLoggedIn && SessionManager.hasValidSession {
                MainTabView(userName: userName)
            } else {
                LoginView()
            }
        }
        .modifier(SessionGuard())   // SECURITY (SR-09): logout, idle and absolute expiry
    }
}
