import SwiftUI


struct SignUpView: View {
    @EnvironmentObject var authService: AuthService
    @Environment(\.dismiss) var dismiss
    var onSignUpSuccess: (() -> Void)? = nil
    var onShowSignIn: (() -> Void)? = nil // Callback to show SignInView
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    private var passwordsMatch: Bool {
        password == confirmPassword && !password.isEmpty
    }
    
    private var isFormValid: Bool {
        !email.isEmpty && 
        !password.isEmpty && 
        password.count >= 6 &&
        passwordsMatch
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background beige
                Color(hex: "F5EFEA")
                    .ignoresSafeArea(.all)
                
                // BG ellipse: 937px width, 765px height, moved up to align with form card
                Ellipse()
                    .fill(Color(hex: "AAB0C5"))
                    .frame(width: 937, height: 765)
                    .position(
                        x: geometry.size.width / 2,
                        y: 238 + 382.5 // top: 238px + half height (moved up with form card)
                    )
                
                // Header: 269px width, 165px height, left: 48px, top: 60px, gap: 12px
                VStack(alignment: .leading, spacing: 12) {
                    // Create Account: 40px font, 48px line-height - using MartinaPlantijn font
                    Text("Create Account")
                        .font(.appMartinaPlantijn(size: 40, weight: .regular))
                        .foregroundColor(.black)
                        .lineSpacing(8) // 48 - 40 = 8
                        .textCase(.none)
                        .frame(width: 269, alignment: .leading)
                    
                    // Description: 16px font, 19px line-height
                    Text("Sign up to save your matches and unlock more recommendations.")
                        .font(.appSans(size: 16, weight: .regular))
                        .foregroundColor(.black)
                        .lineSpacing(3) // 19 - 16 = 3
                        .frame(width: 269, alignment: .leading)
                }
                .frame(width: 269, height: 165, alignment: .topLeading)
                .position(x: 48 + 269/2, y: 60 + 165/2)
                
                // Form card: 320px width, 314px height, left: 31px, top: 245px (moved up by 33px), padding: 24px (matching Quiz Results), gap: 20px (slightly increased spacing)
                VStack(alignment: .leading, spacing: 20) {
                    // Email field: 272px width, gap: 8px
                    VStack(alignment: .leading, spacing: 8) {
                        // Label: 16px font, line-height: 140% (22px)
                        Text("Email")
                            .font(.appSans(size: 16, weight: .regular))
                            .foregroundColor(Color(hex: "1E1E1E"))
                            .lineSpacing(6) // 22 - 16 = 6
                            .frame(width: 272, alignment: .leading)
                        
                        // Input: 12px 16px padding, 40px height, 8px border radius
                        TextField("Enter your email", text: $email)
                            .textFieldStyle(PlainTextFieldStyle())
                            .textContentType(.emailAddress)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)
                            .font(.appSans(size: 16, weight: .regular))
                            .foregroundColor(Color(hex: "1E1E1E"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .frame(height: 40)
                            .background(Color.white)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(hex: "D9D9D9"), lineWidth: 1)
                            )
                    }
                    .frame(width: 272)
                    
                    // Password field: 272px width, gap: 8px
                    VStack(alignment: .leading, spacing: 8) {
                        // Label
                        Text("Password")
                            .font(.appSans(size: 16, weight: .regular))
                            .foregroundColor(Color(hex: "1E1E1E"))
                            .lineSpacing(6) // 22 - 16 = 6
                            .frame(width: 272, alignment: .leading)
                        
                        // Input
                        SecureField("Enter your password", text: $password)
                            .textFieldStyle(PlainTextFieldStyle())
                            .textContentType(.newPassword)
                            .font(.appSans(size: 16, weight: .regular))
                            .foregroundColor(Color(hex: "1E1E1E"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .frame(height: 40)
                            .background(Color.white)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(hex: "D9D9D9"), lineWidth: 1)
                            )
                        
                        // Password validation message (from original)
                        if !password.isEmpty && password.count < 6 {
                            Text("Password must be at least 6 characters")
                                .font(.appSans(size: 12, weight: .regular))
                                .foregroundColor(Color(hex: "8B0000")) // Maroon dark red
                                .frame(width: 272, alignment: .leading)
                        }
                    }
                    .frame(width: 272)
                    
                    // Confirm Password field: 272px width, gap: 8px
                    VStack(alignment: .leading, spacing: 8) {
                        // Label
                        Text("Confirm Password")
                            .font(.appSans(size: 16, weight: .regular))
                            .foregroundColor(Color(hex: "1E1E1E"))
                            .lineSpacing(6) // 22 - 16 = 6
                            .frame(width: 272, alignment: .leading)
                        
                        // Input
                        SecureField("Confirm your password", text: $confirmPassword)
                            .textFieldStyle(PlainTextFieldStyle())
                            .textContentType(.newPassword)
                            .font(.appSans(size: 16, weight: .regular))
                            .foregroundColor(Color(hex: "1E1E1E"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .frame(height: 40)
                            .background(Color.white)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(hex: "D9D9D9"), lineWidth: 1)
                            )
                        
                        // Password match validation message (from original)
                        if !confirmPassword.isEmpty && !passwordsMatch {
                            Text("Passwords do not match")
                                .font(.appSans(size: 12, weight: .regular))
                                .foregroundColor(Color(hex: "8B0000")) // Maroon dark red
                                .frame(width: 272, alignment: .leading)
                        }
                        
                        // Error message from authService - same spacing as password match message
                        if let error = authService.errorMessage {
                            Text(error)
                                .font(.appSans(size: 12, weight: .regular))
                                .foregroundColor(Color(hex: "8B0000")) // Maroon dark red
                                .frame(width: 272, alignment: .leading)
                                .fixedSize(horizontal: false, vertical: true) // Allow text to wrap
                        }
                    }
                    .frame(width: 272)
                }
                .padding(24) // Matching Quiz Results white container card padding
                .frame(width: 324, height: 318) // Increased by 2px on all sides (from 320x314 to 324x318)
                .background(Color.white)
                .cornerRadius(30)
                .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 4)
                .position(x: geometry.size.width / 2, y: 226 + 318/2) // Moved up by another 3px (from 229 to 226)
                
                // Sign Up button - matching SignInView style with 24px spacing below white container
                VStack(spacing: 24) {
                    Button {
                        Task {
                            do {
                                try await authService.signUp(email: email, password: password)
                                onSignUpSuccess?()
                                dismiss()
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
                            Text("Sign Up")
                                .font(.appSans(size: 18, weight: .medium))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(isFormValid ? Color.appMaroon : Color.gray)
                                .cornerRadius(12)
                        }
                    }
                    .disabled(authService.isLoading || !isFormValid)
                    
                    // Sign In link - matching SignInView style
                    HStack(spacing: 0) {
                        Text("Already have an account? ")
                            .font(.appSans(size: 14, weight: .regular))
                            .foregroundColor(.appSecondaryGray)
                        
                        Button("Sign In") {
                            // If callback provided, use it to show SignInView
                            // Otherwise, just dismiss (for cases where SignUpView is standalone)
                            if let onShowSignIn = onShowSignIn {
                                onShowSignIn()
                            } else {
                                dismiss()
                            }
                        }
                        .font(.appSans(size: 14, weight: .medium))
                        .foregroundColor(.appMaroon)
                    }
                }
                .frame(width: 320)
                .position(x: geometry.size.width / 2, y: (226 + 318) + 24 + 50) // Moved up by another 3px to match white container card movement
            }
        }
    }
}

#Preview {
    SignUpView()
        .environmentObject(AuthService())
}

