import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var quizService: QuizService
    @State private var quizHistory: [Quiz] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false
    @State private var selectedImage: UIImage?
    @State private var selectedQuiz: Quiz?
    @State private var showImagePreview = false
    @State private var showShareSheet = false
    @State private var isDeleting = false
    @State private var showQuiz = false
    @State private var loadedQuizIds: Set<UUID> = []
    @State private var failedQuizIds: Set<UUID> = []
    @State private var isEditingUsername = false
    @State private var editedUsername: String = ""
    
    // Get username from UserDefaults or email
    private var userName: String {
        if let email = authService.currentUser?.email {
            let userId = email.components(separatedBy: "@").first ?? "username"
            // Check if custom username exists in UserDefaults
            if let savedUsername = UserDefaults.standard.string(forKey: "username_\(authService.currentUser?.id.uuidString ?? "")"), !savedUsername.isEmpty {
                return savedUsername
            }
            return userId
        }
        return "username"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color.appBeige
                    .ignoresSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Sign out icon at top right (same vertical position as Search bar)
                        HStack {
                            Spacer()
                            Button(action: {
                                Task {
                                    do {
                                        try await authService.signOut()
                                    } catch {
                                        errorMessage = "Failed to sign out: \(error.localizedDescription)"
                                        showError = true
                                    }
                                }
                            }) {
                                ZStack {
                                    // White circle background (only visible on press)
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 40, height: 40)
                                        .opacity(0)
                                    
                                    // Black icon
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                        .font(.system(size: 24))
                                        .foregroundColor(.black)
                                }
                            }
                            .buttonStyle(SignOutButtonStyle())
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 8) // Match Search bar position
                        
                        // Header with Username (centered) and edit functionality
                        ZStack {
                            if isEditingUsername {
                                // Centered TextField for editing
                                TextField("Username", text: $editedUsername)
                                    .font(.appSerif(size: 24, weight: .regular))
                                    .foregroundColor(.appMaroon)
                                    .textFieldStyle(PlainTextFieldStyle())
                                    .multilineTextAlignment(.center)
                                    .autocapitalization(.none)
                                    .autocorrectionDisabled()
                                    .onSubmit {
                                        saveUsername()
                                    }
                                    .frame(maxWidth: 200)
                                    .frame(maxWidth: .infinity) // Center horizontally
                                
                                // Save and Cancel buttons positioned on the right side
                                HStack {
                                    Spacer()
                                    
                                    // Save button
                                    Button(action: {
                                        saveUsername()
                                    }) {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 18))
                                            .foregroundColor(.appMaroon)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .padding(.trailing, 8)
                                    
                                    // Cancel button
                                    Button(action: {
                                        isEditingUsername = false
                                        editedUsername = ""
                                    }) {
                                        Image(systemName: "xmark")
                                            .font(.system(size: 18))
                                            .foregroundColor(.appMaroon)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    
                                    // Spacer to push icons away from sign out button
                                    Spacer()
                                        .frame(width: 40)
                                }
                            } else {
                                // Centered username display
                                HStack(spacing: 8) {
                                    Spacer()
                                    
                                    Text("@\(userName)")
                                        .font(.appSerif(size: 24, weight: .regular))
                                        .foregroundColor(.appMaroon)
                                    
                                    // Pencil icon for editing
                                    Button(action: {
                                        editedUsername = userName
                                        isEditingUsername = true
                                    }) {
                                        Image(systemName: "pencil")
                                            .font(.system(size: 18))
                                            .foregroundColor(.appMaroon)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    
                                    Spacer()
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                        .padding(.bottom, 32)
                        
                        // Quiz Results Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Quiz Results")
                                .font(.appMartinaPlantijn(size: 24, weight: .regular))
                                .foregroundColor(.appMaroon)
                            
                            // Past Quiz Results - Swipeable horizontal list
                            if isLoading {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 40)
                            } else if quizHistory.filter({ quiz in
                                quiz.generatedImageUrl != nil && !failedQuizIds.contains(quiz.id)
                            }).isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "photo.on.rectangle.angled")
                                        .font(.system(size: 48))
                                        .foregroundColor(.appSecondaryGray)
                                    Text("No quiz results yet")
                                        .font(.system(size: 16, weight: .regular, design: .default))
                                        .foregroundColor(.appSecondaryGray)
                                    Text("Take a quiz to see your results here")
                                        .font(.system(size: 14, weight: .regular, design: .default))
                                        .foregroundColor(.appSecondaryGray)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 40)
                            } else {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(quizHistory.filter { quiz in
                                            quiz.generatedImageUrl != nil && !failedQuizIds.contains(quiz.id)
                                        }) { quiz in
                                            QuizImageCard(
                                                quiz: quiz,
                                                onImageLoaded: {
                                                    loadedQuizIds.insert(quiz.id)
                                                    failedQuizIds.remove(quiz.id)
                                                },
                                                onImageFailed: {
                                                    failedQuizIds.insert(quiz.id)
                                                },
                                                onTap: { image in
                                                    selectedImage = image
                                                    selectedQuiz = quiz
                                                    showImagePreview = true
                                                }
                                            )
                                            .id(quiz.id)
                                        }
                                    }
                                    .padding(.horizontal, 4)
                                }
                            }
                        }
                        .padding(24)
                        .background(Color.white)
                        .cornerRadius(24) // Matching fragrance cards
                        .padding(.horizontal, 24)
                        .padding(.bottom, 16)
                        
                        // Privacy Policy
                        NavigationLink(destination: PrivacyPolicyView()) {
                            HStack {
                                Text("Privacy Policy")
                                    .font(.system(size: 18, weight: .regular, design: .default))
                                    .foregroundColor(.appMaroon)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 24))
                                    .foregroundColor(.appMaroon)
                            }
                            .padding(24)
                            .background(Color.white)
                            .cornerRadius(24) // Matching fragrance cards
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 24)
                        .padding(.bottom, 100)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .fullScreenCover(isPresented: $showQuiz) {
            QuizView()
        }
        .sheet(isPresented: $showImagePreview) {
            if let image = selectedImage {
                ImagePreviewSheet(
                    image: image,
                    onShare: {
                        showImagePreview = false
                        showShareSheet = true
                    },
                    onDismiss: {
                        showImagePreview = false
                        selectedQuiz = nil
                    },
                    onDelete: {
                        deleteQuizImage()
                    },
                    isDeleting: isDeleting
                )
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let image = selectedImage {
                ShareSheet(activityItems: [image])
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage ?? "An unknown error occurred")
        }
        .onAppear {
            loadQuizHistory()
            // Initialize editedUsername with current username
            editedUsername = userName
        }
        .refreshable {
            loadQuizHistory()
        }
    }
    
    // MARK: - Helper Methods
    
    private func loadQuizHistory() {
        Task {
            do {
                let quizzes = try await quizService.fetchQuizHistory()
                await MainActor.run {
                    quizHistory = quizzes
                    loadedQuizIds.removeAll()
                    failedQuizIds.removeAll()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to load quiz history: \(error.localizedDescription)"
                    showError = true
                }
            }
        }
    }
    
    private func deleteQuizImage() {
        guard let quiz = selectedQuiz,
              let imagePath = quiz.generatedImageUrl else {
            errorMessage = "No image to delete"
            showError = true
            return
        }
        
        isDeleting = true
        
        Task {
            do {
                if !imagePath.hasPrefix("http://") && !imagePath.hasPrefix("https://") && !imagePath.hasPrefix("file://") {
                    try await StorageService.shared.deleteQuizResultImage(filePath: imagePath)
                }
                
                try await quizService.removeQuizImageUrl(quizId: quiz.id)
                
                await MainActor.run {
                    showImagePreview = false
                    selectedImage = nil
                    selectedQuiz = nil
                    isDeleting = false
                    loadQuizHistory()
                }
            } catch {
                await MainActor.run {
                    isDeleting = false
                    errorMessage = "Failed to delete image: \(error.localizedDescription)"
                    showError = true
                }
            }
        }
    }
    
    private func saveUsername() {
        // Trim whitespace
        let trimmedUsername = editedUsername.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Validate username
        guard !trimmedUsername.isEmpty else {
            errorMessage = "Username cannot be empty"
            showError = true
            isEditingUsername = false
            return
        }
        
        // Save to UserDefaults
        if let userId = authService.currentUser?.id.uuidString {
            UserDefaults.standard.set(trimmedUsername, forKey: "username_\(userId)")
        }
        
        // Exit editing mode
        isEditingUsername = false
        editedUsername = ""
    }
}

// MARK: - Tag View

struct TagView: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .regular, design: .default))
            .foregroundColor(.appMaroon)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.appBeige)
            .overlay(
                RoundedRectangle(cornerRadius: 30)
                    .stroke(Color.appMaroon, lineWidth: 1)
            )
            .cornerRadius(30)
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.width ?? 0,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var frames: [CGRect] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                frames.append(CGRect(x: currentX, y: currentY, width: size.width, height: size.height))
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
            }
            
            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}

// MARK: - Quiz Image Card

struct QuizImageCard: View {
    let quiz: Quiz
    let onImageLoaded: () -> Void
    let onImageFailed: () -> Void
    let onTap: (UIImage) -> Void
    @State private var image: UIImage?
    @State private var isLoading = true
    @State private var hasFailed = false
    @State private var retryCount = 0
    
    var body: some View {
        Button(action: {
            guard let image = image, !isLoading else { return }
            onTap(image)
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.appLightGray)
                    .frame(width: 120, height: 160)
                
                if isLoading {
                    ProgressView()
                } else if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 120, height: 160)
                        .clipped()
                        .cornerRadius(16)
                } else {
                    ProgressView()
                }
                
                // Date overlay
                if let createdAt = quiz.createdAt {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Text(formatDate(createdAt))
                                .font(.system(size: 10, weight: .medium, design: .default))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 4)
                                .background(Color.black.opacity(0.6))
                                .cornerRadius(6)
                                .padding(6)
                        }
                    }
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isLoading || image == nil)
        .onAppear {
            loadImage()
        }
    }
    
    private func loadImage() {
        guard let imageUrl = quiz.generatedImageUrl else {
            isLoading = false
            hasFailed = true
            return
        }
        
        if retryCount >= 3 {
            isLoading = false
            hasFailed = true
            return
        }
        
        if imageUrl.hasPrefix("http://") || imageUrl.hasPrefix("https://") || !imageUrl.contains("://") {
            Task {
                do {
                    if let loadedImage = try await StorageService.shared.downloadImage(from: imageUrl) {
                        await MainActor.run {
                            image = loadedImage
                            isLoading = false
                            hasFailed = false
                            onImageLoaded()
                        }
                    } else {
                        await handleLoadFailure()
                    }
                } catch {
                    await handleLoadFailure()
                }
            }
            return
        }
        
        if imageUrl.hasPrefix("file://") {
            if let url = URL(string: imageUrl),
               let imageData = try? Data(contentsOf: url),
               let loadedImage = UIImage(data: imageData) {
                image = loadedImage
                isLoading = false
                hasFailed = false
                onImageLoaded()
                return
            }
        }
        
        if let url = URL(string: imageUrl) {
            let filePath = url.path
            if let imageData = try? Data(contentsOf: URL(fileURLWithPath: filePath)),
               let loadedImage = UIImage(data: imageData) {
                image = loadedImage
                isLoading = false
                hasFailed = false
                onImageLoaded()
                return
            }
        }
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let imagePath = documentsPath.appendingPathComponent("quiz_\(quiz.id.uuidString).jpg")
        
        if let imageData = try? Data(contentsOf: imagePath),
           let loadedImage = UIImage(data: imageData) {
            image = loadedImage
            isLoading = false
            hasFailed = false
            onImageLoaded()
        } else {
            Task {
                await handleLoadFailure()
            }
        }
    }
    
    private func handleLoadFailure() async {
        await MainActor.run {
            retryCount += 1
        }
        
        let shouldRetry = await MainActor.run {
            if let createdAt = quiz.createdAt,
               Date().timeIntervalSince(createdAt) < 300,
               retryCount < 3 {
                return true
            }
            return false
        }
        
        if shouldRetry {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            await MainActor.run {
                loadImage()
            }
        } else {
            await MainActor.run {
                isLoading = false
                hasFailed = true
                onImageFailed()
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

// MARK: - Sign Out Button Style

struct SignOutButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                Circle()
                    .fill(Color.white)
                    .opacity(configuration.isPressed ? 1.0 : 0.0)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Privacy Policy View

struct PrivacyPolicyView: View {
    var body: some View {
        ZStack {
            // Beige background
            Color.appBeige
                .ignoresSafeArea(.all)
            
            WebView(url: URL(string: "https://btinsley19.github.io/Privacy/")!)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Web View for Privacy Policy

import WebKit

struct WebView: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.backgroundColor = UIColor(hex: "f5efea") // App beige background
        webView.isOpaque = false // Allow background to show through
        webView.scrollView.backgroundColor = UIColor(hex: "f5efea") // Beige background for scroll view
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        let request = URLRequest(url: url)
        webView.load(request)
        webView.backgroundColor = UIColor(hex: "f5efea") // Ensure beige background
        webView.scrollView.backgroundColor = UIColor(hex: "f5efea")
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // Inject CSS to update background, remove top padding, center title, and add horizontal padding
            let css = """
                document.body.style.background = '#f5efea';
                document.body.style.margin = '0';
                document.body.style.padding = '0';
                var container = document.querySelector('.container');
                if (container) {
                    container.style.paddingTop = '0';
                    container.style.marginTop = '0';
                    container.style.paddingLeft = '24px';
                    container.style.paddingRight = '24px';
                }
                var h1 = document.querySelector('h1');
                if (h1) {
                    h1.style.marginTop = '0';
                    h1.style.paddingTop = '0';
                    h1.style.textAlign = 'center';
                }
            """
            webView.evaluateJavaScript(css, completionHandler: nil)
        }
        
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("WebView failed to load: \(error.localizedDescription)")
        }
    }
}

// MARK: - UIColor Hex Extension
extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthService())
        .environmentObject(QuizService())
}
