import SwiftUI
import UIKit

struct QuizResultsView: View {
    @EnvironmentObject var quizService: QuizService
    @EnvironmentObject var authService: AuthService
    @Environment(\.dismiss) var dismiss
    var onDismiss: (() -> Void)? = nil
    var onBack: (() -> Void)? = nil
    
    @State private var isGeneratingImage = false
    @State private var showPreview = false
    @State private var showShareSheet = false
    @State private var shareImage: UIImage?
    @State private var errorMessage: String?
    @State private var showError = false
    @State private var showSignUp = false
    @State private var showSignIn = false
    @State private var shouldShowSignInAfterDismiss = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color.appBeige
                    .ignoresSafeArea(.all)
                
                // Decorative curved shape at bottom
                GeometryReader { geometry in
                    Ellipse()
                        .fill(Color.appDustyBlue.opacity(0.4))
                        .frame(width: geometry.size.width * 1.5, height: geometry.size.height * 0.3)
                        .position(x: geometry.size.width / 2, y: geometry.size.height * 0.85)
                }
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                ScrollView {
                        VStack(spacing: 0) {
                        // Header
                            VStack(alignment: .center, spacing: 8) {
                                Text("Your Matches")
                                    .font(.appSerif(size: 36, weight: .regular))
                                    .foregroundColor(.appMaroon)
                                .multilineTextAlignment(.center)
                            
                                Text("Based on your preferences, we've compiled your top 5 fragrances")
                                    .font(.appSans(size: 14, weight: .regular))
                                    .foregroundColor(.appMaroon)
                                .multilineTextAlignment(.center)
                        }
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 24)
                        .padding(.top, 32)
                            .padding(.bottom, 32)
                        
                        // Recommendations
                        if quizService.recommendations.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 50))
                                    .foregroundColor(.appMaroon)
                                
                                Text("No recommendations found")
                                        .font(.appHeadline)
                                        .foregroundColor(.appMaroon)
                            }
                            .padding(.top, 60)
                        } else {
                                VStack(spacing: 16) {
                                    ForEach(Array(quizService.recommendations.prefix(5).enumerated()), id: \.element.id) { index, fragrance in
                                    NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                                        FragranceRecommendationCard(
                                            fragrance: fragrance,
                                            rank: index + 1
                                        )
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                                .padding(.horizontal, 24)
                        
                                // Create account container (only for unauthenticated users)
                            if !authService.isAuthenticated {
                                VStack(spacing: 16) {
                                        Image(systemName: "lock")
                                            .font(.system(size: 40))
                                            .foregroundColor(Color(hex: "5a4a42"))
                                        
                                        Text("Create an account to save your results")
                                            .font(.appSerif(size: 24, weight: .regular))
                                            .foregroundColor(.appMaroon)
                                            .multilineTextAlignment(.center)
                                        
                                        Text("Sign up to save your quiz results and access them anytime")
                                            .font(.appSans(size: 14, weight: .regular))
                                            .foregroundColor(.appSecondaryGray)
                                            .multilineTextAlignment(.center)
                                    
                                    Button(action: {
                                        showSignUp = true
                                    }) {
                                        Text("Sign Up to Save Results")
                                                .font(.appSans(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity)
                                                .padding(.vertical, 16)
                                            .background(Color.appMaroon)
                                            .cornerRadius(12)
                                    }
                                    
                                    Button(action: {
                                        showSignIn = true
                                    }) {
                                            Text("Log In if you already have an account")
                                                .font(.appSans(size: 14, weight: .regular))
                                            .foregroundColor(.appMaroon)
                                    }
                                }
                                    .padding(32)
                                    .background(Color(hex: "e8e0d8"))
                                    .cornerRadius(24)
                                    .padding(.horizontal, 24)
                                    .padding(.top, 32)
                                }
                                
                                // Add bottom padding for scroll
                                Spacer()
                                    .frame(height: 120)
                            }
                        }
                    }
                    
                    // Bottom navigation buttons
                    VStack(spacing: 0) {
                        HStack(spacing: 16) {
                            if !authService.isAuthenticated {
                                Button(action: {
                                    if let onBack = onBack {
                                        onBack()
                                    } else if let onDismiss = onDismiss {
                                        onDismiss()
                                    } else {
                                        dismiss()
                                    }
                                }) {
                                    Text("Back")
                                        .font(.appSans(size: 18, weight: .semibold))
                                        .foregroundColor(.appMaroon)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 16)
                                        .background(Color.white)
                                        .cornerRadius(30)
                                }
                                
                                Button(action: {
                                    showSignUp = true
                                }) {
                                    Text("Sign Up")
                                        .font(.appSans(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 16)
                                        .background(Color.appMaroon)
                                        .cornerRadius(30)
                                }
                            } else {
                                // Authenticated users see normal buttons
                                Button(action: {
                                    if let onDismiss = onDismiss {
                                        onDismiss()
                                    } else {
                                        dismiss()
                                    }
                                }) {
                                    Text("Done")
                                        .font(.appSans(size: 18, weight: .semibold))
                                        .foregroundColor(.appMaroon)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 16)
                                        .background(Color.white)
                                        .cornerRadius(30)
                                }
                                
                                Button(action: {
                                    generateAndShareImage()
                                }) {
                                    HStack {
                                        if isGeneratingImage {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        } else {
                                            Image(systemName: "square.and.arrow.up")
                                        }
                                        Text(isGeneratingImage ? "Generating..." : "Share Results")
                                    }
                                    .font(.appSans(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(isGeneratingImage ? Color.appMaroon.opacity(0.7) : Color.appMaroon)
                                    .cornerRadius(30)
                                }
                                .disabled(isGeneratingImage)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 24)
                    }
                    .background(Color.appBeige)
                    }
                }
            }
        .navigationBarHidden(true)
        .sheet(isPresented: $showPreview) {
            if let shareImage = shareImage {
                ImagePreviewSheet(
                    image: shareImage,
                    onShare: {
                        showPreview = false
                        showShareSheet = true
                    },
                    onDismiss: {
                        showPreview = false
                    }
                )
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let shareImage = shareImage {
                ShareSheet(activityItems: [shareImage])
            }
        }
        .sheet(isPresented: $showSignUp) {
            SignUpView(
                onSignUpSuccess: {
                    // Save pending quiz after successful signup
                    Task {
                        do {
                            try await quizService.savePendingQuiz()
                        } catch {
                            errorMessage = "Failed to save quiz: \(error.localizedDescription)"
                            showError = true
                        }
                    }
                },
                onShowSignIn: {
                    // Mark that we should show SignIn after SignUp dismisses
                    shouldShowSignInAfterDismiss = true
                    showSignUp = false
                }
            )
        }
        .sheet(isPresented: $showSignIn) {
            SignInView()
        }
        .onChange(of: showSignUp) { oldValue, newValue in
            // When SignUpView is dismissed and we should show SignIn, present it
            if !newValue && shouldShowSignInAfterDismiss {
                shouldShowSignInAfterDismiss = false
                showSignIn = true
            }
        }
        .onChange(of: authService.isAuthenticated) { oldValue, newValue in
            // If user just authenticated and we have a pending quiz, save it
            if newValue && !oldValue && quizService.pendingQuiz != nil {
                Task {
                    do {
                        try await quizService.savePendingQuiz()
                    } catch {
                        errorMessage = "Failed to save quiz: \(error.localizedDescription)"
                        showError = true
                    }
                }
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") {
                showError = false
            }
        } message: {
            if let error = errorMessage {
                Text(error)
            }
        }
    }
    
    // MARK: - Image Generation
    
    private func generateAndShareImage() {
        guard let quiz = quizService.currentQuiz,
              !quizService.recommendations.isEmpty else {
            errorMessage = "No quiz data available"
            showError = true
            return
        }
        
        isGeneratingImage = true
        
        Task {
            do {
                // Get user name from email
                let userName = authService.currentUser?.email.components(separatedBy: "@").first
                
                // Create the card view
                let cardView = ResultsCardView(
                    recommendations: quizService.recommendations,
                    feelings: quiz.feelings,
                    scentFamilies: quiz.scentFamilies,
                    userName: userName
                )
                
                // Generate image (taller to fit all content)
                let cardSize = CGSize(width: 1080, height: 1620)
                let image: UIImage?
                
                if #available(iOS 16.0, *) {
                    image = await ImageGenerator.generateImageWithRenderer(
                        from: cardView,
                        size: cardSize
                    )
                } else {
                    image = await ImageGenerator.generateImage(
                        from: cardView,
                        size: cardSize
                    )
                }
                
                await MainActor.run {
                    isGeneratingImage = false
                    
                    if let image = image {
                        shareImage = image
                        showPreview = true
                        
                        // Optionally save to database (async, don't block)
                        Task {
                            await saveImageToDatabase(quizId: quiz.id, image: image)
                        }
                    } else {
                        errorMessage = "Failed to generate image. Please try again."
                        showError = true
                    }
                }
            } catch {
                await MainActor.run {
                    isGeneratingImage = false
                    errorMessage = "Error generating image: \(error.localizedDescription)"
                    showError = true
                }
            }
        }
    }
    
    private func saveImageToDatabase(quizId: UUID, image: UIImage) async {
        // Upload to Supabase Storage for persistence across devices and sessions
        do {
            print("📤 QuizResultsView: Starting image upload for quiz \(quizId)")
            let filePath = try await StorageService.shared.uploadQuizResultImage(image: image, quizId: quizId)
            
            print("✅ QuizResultsView: Image uploaded successfully. File path: \(filePath)")
            
            // Update quiz with Supabase Storage file path
            try await quizService.updateQuizImageUrl(quizId: quizId, imageUrl: filePath)
            
            print("✅ QuizResultsView: Quiz updated with image URL: \(filePath)")
        } catch {
            print("❌ QuizResultsView: Failed to upload image to Supabase Storage: \(error)")
            print("   Error details: \(error.localizedDescription)")
            
            // Fallback: Save locally as backup (but this won't persist across devices)
            if let imageData = image.jpegData(compressionQuality: 0.9) {
                let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let imagePath = documentsPath.appendingPathComponent("quiz_\(quizId.uuidString).jpg")
                
                do {
                    try imageData.write(to: imagePath)
                    let localUrl = imagePath.absoluteString
                    print("💾 QuizResultsView: Saved image locally as fallback: \(localUrl)")
                    try? await quizService.updateQuizImageUrl(quizId: quizId, imageUrl: localUrl)
                } catch {
                    print("❌ QuizResultsView: Failed to save image locally: \(error)")
                }
            }
        }
    }
}

// MARK: - Image Preview Sheet

struct ImagePreviewSheet: View {
    let image: UIImage
    let onShare: () -> Void
    let onDismiss: () -> Void
    var onDelete: (() -> Void)? = nil // Optional delete callback
    var isDeleting: Bool = false // Optional loading state for delete
    
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Beige background matching app theme
                Color.appBeige
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Custom header with buttons
                    HStack {
                        // Cancel button
                        Button(action: onDismiss) {
                            Text("Cancel")
                                .font(.appSans(size: 17, weight: .regular))
                                .foregroundColor(.appMaroon)
                        }
                        
                        Spacer()
                        
                        // Action buttons
                        HStack(spacing: 20) {
                            if let onDelete = onDelete {
                                Button(action: {
                                    showDeleteConfirmation = true
                                }) {
                                    if isDeleting {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .appMaroon))
                                    } else {
                                        Image(systemName: "trash")
                                            .font(.system(size: 20))
                                            .foregroundColor(.appMaroon)
                                    }
                                }
                                .disabled(isDeleting)
                            }
                            
                            Button(action: onShare) {
                                HStack(spacing: 6) {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.system(size: 18))
                                    Text("Share")
                                        .font(.appSans(size: 17, weight: .semibold))
                                }
                                .foregroundColor(.appMaroon)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 16)
                    
                    // Image preview with scroll
                    GeometryReader { geometry in
                        ScrollView([.horizontal, .vertical], showsIndicators: false) {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: min(image.size.width, geometry.size.width))
                                .frame(maxHeight: geometry.size.height)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
            .navigationBarHidden(true)
            .confirmationDialog("Delete Image", isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    onDelete?()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Are you sure you want to delete this quiz result image? This action cannot be undone.")
            }
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Fragrance Recommendation Card

struct FragranceRecommendationCard: View {
    let fragrance: Fragrance
    let rank: Int
    @EnvironmentObject var savedFragranceService: SavedFragranceService
    @State private var isSaved = false
    @State private var isLoadingSaved = false
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
        HStack(spacing: 16) {
            // Fragrance image
            AsyncImage(url: URL(string: fragrance.imageUrl)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                        .fill(Color.appLightGray)
            }
                .frame(width: 96, height: 96)
            .cornerRadius(12)
            .clipped()
            
            // Fragrance info
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(rank). \(fragrance.brand)")
                        .font(.appSans(size: 12, weight: .regular))
                        .foregroundColor(.appMaroon)
                    
                Text(fragrance.name)
                        .font(.appSerif(size: 20, weight: .regular))
                        .foregroundColor(.appMaroon)
                        .lineLimit(2)
                    
                    if let description = fragrance.description {
                        Text(description)
                            .font(.appSans(size: 12, weight: .regular))
                            .foregroundColor(.appSecondaryGray)
                            .lineLimit(2)
                    }
                    
                    HStack(spacing: 8) {
                        // Price
                        if let priceTier = PriceTier(rawValue: fragrance.priceTier) {
                            Text("$\(priceTier == .budget ? "100" : priceTier == .midRange ? "140" : "200")")
                                .font(.appSans(size: 18, weight: .semibold))
                                .foregroundColor(.appMaroon)
                        }
                    
                    // Rating
                    if let rating = fragrance.ratingValue {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                    .foregroundColor(.appMaroon)
                                    .font(.system(size: 16))
                            Text(String(format: "%.1f", rating))
                                    .font(.appSans(size: 14, weight: .regular))
                                    .foregroundColor(.appMaroon)
                        }
                    }
                }
            }
            
            Spacer()
            }
            .padding(24)
            .background(Color.white)
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
            
            // Heart icon on top-right of card container
            Button(action: toggleSave) {
                Image(systemName: isSaved ? "heart.fill" : "heart")
                    .foregroundColor(.appMaroon)
                    .font(.system(size: 24))
            }
            .buttonStyle(PlainButtonStyle())
            .allowsHitTesting(!isLoadingSaved)
            .opacity(isLoadingSaved ? 0.6 : 1.0)
            .padding(.top, 16)
            .padding(.trailing, 16)
        }
        .opacity(1.0) // Ensure full opacity
        .onAppear {
            checkIfSaved()
        }
    }
    
    // MARK: - Helper Methods
    
    private func checkIfSaved() {
        Task {
            isSaved = await savedFragranceService.isSaved(fragrance)
        }
    }
    
    private func toggleSave() {
        Task {
            isLoadingSaved = true
            do {
                if isSaved {
                    try await savedFragranceService.unsaveFragrance(fragrance)
                    isSaved = false
                } else {
                    try await savedFragranceService.saveFragrance(fragrance)
                    isSaved = true
                }
            } catch {
                print("Error toggling save: \(error.localizedDescription)")
            }
            isLoadingSaved = false
        }
    }
}

#Preview {
    QuizResultsView()
        .environmentObject({
            let service = QuizService()
            service.recommendations = [
                Fragrance(
                    id: UUID(),
                    name: "Sample Fragrance",
                    brand: "Sample Brand",
                    priceTier: 2,
                    imageUrl: "https://example.com/image.jpg",
                    purchaseUrl: nil,
                    ratingValue: 4.5,
                ratingCount: 50,
                    topNotes: ["Bergamot", "Lemon"],
                    middleNotes: ["Jasmine", "Rose"],
                    baseNotes: ["Sandalwood", "Musk"],
                    accord1: "citrus",
                    accord2: "floral",
                    accord3: "woody",
                    accord4: nil,
                    accord5: nil,
                    description: "A beautiful fragrance",
                    gender: "unisex",
                    createdAt: nil,
                    updatedAt: nil
                )
            ]
            return service
        }())
        .environmentObject(SavedFragranceService())
        .environmentObject(AuthService())
}

