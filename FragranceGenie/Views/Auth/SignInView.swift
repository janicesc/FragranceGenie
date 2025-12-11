import SwiftUI

struct SignInView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var quizService: QuizService
    @State private var email = ""
    @State private var password = ""
    @State private var showingSignUp = false
    @State private var showingQuiz = false
    
    var body: some View {
        ZStack {
            // Background
            Color.appBeige
                .ignoresSafeArea(.all)
            
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 0) {
                    // Header - centered
                    VStack(spacing: 8) {
                        Text("Fragrance Genie")
                            .font(.appSerif(size: 32, weight: .regular))
                            .foregroundColor(.appMaroon)
                        
                        Text("Find your perfect scent")
                            .font(.appSans(size: 16, weight: .regular))
                            .foregroundColor(.appSecondaryGray)
                    }
                    .padding(.bottom, 40)
                    
                    // Form
                    VStack(spacing: 24) {
                        // Email field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(.appSans(size: 14, weight: .regular))
                                .foregroundColor(.appSecondaryGray)
                            
                            TextField("Enter your email", text: $email)
                                .textFieldStyle(PlainTextFieldStyle())
                                .textContentType(.emailAddress)
                                .autocapitalization(.none)
                                .keyboardType(.emailAddress)
                                .font(.appSans(size: 16, weight: .regular))
                                .foregroundColor(Color(hex: "1E1E1E"))
                                .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "D9D9D9"), lineWidth: 1)
                            )
                        }
                        
                        // Password field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.appSans(size: 14, weight: .regular))
                                .foregroundColor(.appSecondaryGray)
                            
                            ZStack(alignment: .leading) {
                                if password.isEmpty {
                                    Text("Enter your password")
                                        .font(.appSans(size: 16, weight: .regular))
                                        .foregroundColor(Color(hex: "C7C7C7"))
                                        .padding(.horizontal, 16)
                                }
                                SecureField("", text: $password)
                                    .textFieldStyle(PlainTextFieldStyle())
                                    .textContentType(.password)
                                    .font(.appSans(size: 16, weight: .regular))
                                    .foregroundColor(Color(hex: "1E1E1E"))
                                    .padding(.horizontal, 16)
                            }
                            .padding(.vertical, 12)
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "D9D9D9"), lineWidth: 1)
                            )
                            
                            // Error message - positioned below password field with same spacing as SignUpView
                            if let error = authService.errorMessage {
                                Text(error)
                                    .font(.appSans(size: 12, weight: .regular))
                                    .foregroundColor(Color(hex: "8B0000")) // Maroon dark red
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        
                        // Sign In button
                        Button {
                            Task {
                                do {
                                    try await authService.signIn(email: email, password: password)
                                    // Save pending quiz if exists
                                    if quizService.pendingQuiz != nil {
                                        try? await quizService.savePendingQuiz()
                                    }
                                } catch {
                                    // Error handled by authService.errorMessage
                                }
                            }
                        } label: {
                            if authService.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color.appMaroon)
                                    .cornerRadius(12)
                            } else {
                                Text("Sign In")
                                    .font(.appSans(size: 18, weight: .medium))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color.appMaroon)
                                    .cornerRadius(12)
                            }
                        }
                        .disabled(authService.isLoading || email.isEmpty || password.isEmpty)
                        
                        // Sign Up link
                        HStack(spacing: 0) {
                            Text("Don't have an account? ")
                                .font(.appSans(size: 14, weight: .regular))
                                .foregroundColor(.appSecondaryGray)
                            
                            Button("Sign Up") {
                                showingSignUp = true
                            }
                            .font(.appSans(size: 14, weight: .medium))
                            .foregroundColor(.appMaroon)
                        }
                        
                        // Take Quiz button
                        Button {
                            showingQuiz = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 20, weight: .regular))
                                Text("Take Quiz")
                            }
                            .font(.appSans(size: 18, weight: .medium))
                            .foregroundColor(.appMaroon)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color(hex: "AAB0C5"))
                            .cornerRadius(12)
                        }
                    }
                    .frame(maxWidth: 400)
                    .padding(.horizontal, 32)
                }
                
                Spacer()
            }
        }
        .sheet(isPresented: $showingSignUp) {
            SignUpView()
        }
        .fullScreenCover(isPresented: $showingQuiz) {
            QuizView()
        }
    }
}

#Preview {
    SignInView()
        .environmentObject(AuthService())
        .environmentObject(QuizService())
}
