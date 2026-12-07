import SwiftUI

struct ContentView: View {
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    @AppStorage("userName") var userName: String = ""

    var body: some View {
        Group {
            if isLoggedIn {
                MainTabView(userName: userName)
            } else {
                LoginView()
            }
        }
    }
}
