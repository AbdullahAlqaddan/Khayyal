import SwiftUI

struct LoginView: View {
    @AppStorage("isLoggedIn") private var isLoggedIn = false
    @AppStorage("userName") var userName: String = ""
    @AppStorage("rememberMe") private var rememberMe = false
    @AppStorage("savedUserName") private var savedUserName = ""
    
    @State private var name = ""
    @State private var memberID = ""
    @State private var password = ""   // SECURITY (SR-04/SR-08): never stored; only its salted hash is kept
    @State private var errorMessage = ""
    @State private var showError = false
    
    var isNameValid: Bool {
        let nameRegex = "^[\\p{L} ]+$"
        let nameTest = NSPredicate(format:"SELF MATCHES %@", nameRegex)
        return nameTest.evaluate(with: name) && !name.isEmpty && name.count <= InputValidator.maxNameLength
    }
    
    var isMemberIDValid: Bool {
        let idRegex = "^[0-9]+$"
        let idTest = NSPredicate(format:"SELF MATCHES %@", idRegex)
        return idTest.evaluate(with: memberID) && !memberID.isEmpty && memberID.count <= 15
    }
    
    var body: some View {
        ZStack {
            Color(hex: "#1A4D2E").ignoresSafeArea()
            VStack(spacing: 30) {
                Text("خيّال")
                    .font(.system(size: 70, weight: .black, design: .serif))
                    .foregroundColor(Color(hex: "#F5F1E8"))
                
                VStack(spacing: 15) {
                    VStack(alignment: .trailing, spacing: 5) {
                        TextField("الاسم الكريم (أحرف فقط)", text: $name)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .multilineTextAlignment(.center)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(!name.isEmpty && !isNameValid ? Color.red : Color.clear, lineWidth: 2)
                            )
                    }
                    
                    VStack(alignment: .trailing, spacing: 5) {
                        TextField("رقم العضوية (أرقام فقط)", text: $memberID)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .multilineTextAlignment(.center)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(!memberID.isEmpty && !isMemberIDValid ? Color.red : Color.clear, lineWidth: 2)
                            )
                    }
                    
                    // SECURITY (SR-04/SR-08): password field, same style as the fields above
                    VStack(alignment: .trailing, spacing: 5) {
                        SecureField("كلمة المرور", text: $password)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .multilineTextAlignment(.center)
                    }
                    
                    Toggle("تذكرني", isOn: $rememberMe)
                        .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#8B6F47")))
                        .foregroundColor(.white)
                        .padding(.horizontal)
                }
                .padding(.horizontal, 30)
                
                if showError {
                    Text(errorMessage)
                        .foregroundColor(.yellow)
                        .font(.caption)
                        .bold()
                }
                
                Button(action: {
                    if isNameValid && isMemberIDValid && !password.isEmpty {
                        // SECURITY (SR-04/SR-08/SR-09): verify the password hash, apply lockout, start a session
                        let result = AuthService.login(name: name, memberID: memberID, password: password)
                        password = ""
                        switch result {
                        case .success:
                            showError = false
                            if rememberMe { savedUserName = name }
                            self.userName = name
                            UserDefaults.standard.set(true, forKey: "isLoggedIn")
                            self.isLoggedIn = true
                        case .invalidCredentials:
                            errorMessage = SafeErrorMessages.invalidCredentials
                            showError = true
                        case .locked:
                            errorMessage = SafeErrorMessages.accountLocked
                            showError = true
                        case .weakPassword:
                            errorMessage = SafeErrorMessages.weakPassword
                            showError = true
                        case .unavailable:
                            errorMessage = SafeErrorMessages.unexpected
                            showError = true
                        }
                    } else {
                        errorMessage = "تأكد من كتابة الاسم بالأحرف ورقم العضوية بالأرقام وكلمة المرور"
                        showError = true
                    }
                }) {
                    Text("تسجيل الدخول")
                        .font(.headline)
                        .foregroundColor(Color(hex: "#1A4D2E"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#F5F1E8"))
                        .cornerRadius(12)
                }
                .padding(.horizontal, 30)
                
                Spacer()
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}
