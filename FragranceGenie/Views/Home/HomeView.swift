import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var quizService: QuizService
    @EnvironmentObject var fragranceService: FragranceService
    @Binding var selectedTab: Int
    @State private var showQuiz = false
    @State private var isLoadingQuiz = true // Start as true to show loading initially
    @State private var trendingFragrances: [Fragrance] = []
    @State private var isLoadingTrending = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background - beige throughout, including status bar area
                Color.appBeige
                    .ignoresSafeArea(.all, edges: .all)
                
                VStack(spacing: 0) {
                ScrollView {
                        VStack(spacing: 0) {
                            // Search Bar - at the very top (tappable to navigate to Search)
                            Button(action: {
                                // Navigate to Search tab (index 2)
                                selectedTab = 2
                            }) {
                                ZStack(alignment: .trailing) {
                                    TextField("Search", text: .constant(""))
                                        .textFieldStyle(PlainTextFieldStyle())
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .padding(.trailing, 48)
                                        .background(Color.white)
                                        .cornerRadius(30)
                                        .foregroundColor(.appMaroon)
                                        .accentColor(.appMaroon)
                                        .font(.system(size: 16, weight: .regular, design: .default))
                                        .disabled(true) // Disable text input, navigation handles it
                                    
                                    Image(systemName: "magnifyingglass")
                                        .foregroundColor(.appMaroon)
                                        .font(.system(size: 20))
                                        .padding(.trailing, 16)
                                }
                            }
                            .buttonStyle(PlainButtonStyle())
                            .padding(.horizontal, 24)
                            .padding(.top, 8) // Small padding for status bar
                            .padding(.bottom, 24)
                        
                        // Greeting
                        HStack {
                            if let user = authService.currentUser {
                                // Check for saved username in UserDefaults first
                                let savedUsername = UserDefaults.standard.string(forKey: "username_\(user.id.uuidString)")
                                let displayName = savedUsername?.isEmpty == false ? savedUsername! : (user.email.components(separatedBy: "@").first?.lowercased() ?? "Name")
                                Text("Hi, \(displayName)!")
                                    .font(.appSerif(size: 36, weight: .regular))
                                    .foregroundColor(.appMaroon)
                            } else {
                                Text("Hi, Name!")
                                    .font(.appSerif(size: 36, weight: .regular))
                                    .foregroundColor(.appMaroon)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)
                        
                        if isLoadingQuiz {
                            ProgressView()
                                .padding(.top, 40)
                                .padding(.bottom, 96)
                        } else if quizService.recommendations.isEmpty {
                            // No quiz taken yet - show CTA
                            noQuizView
                                .padding(.top, 40)
                                .padding(.bottom, 96)
                        } else {
                            // Your Top 5 Section
                            VStack(alignment: .leading, spacing: 0) {
                                Text("Your Top 5")
                                    .font(.appMartinaPlantijn(size: 22, weight: .regular))
                                    .foregroundColor(.appMaroon)
                                    .padding(.horizontal, 24)
                                    .padding(.bottom, 16)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 16) {
                                        ForEach(Array(quizService.recommendations.prefix(5).enumerated()), id: \.element.id) { index, fragrance in
                                            NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                                                FragranceHomeCard(
                                                    fragrance: fragrance,
                                                    rank: index + 1
                                                )
                                            }
                                            .buttonStyle(PlainButtonStyle())
                                        }
                                    }
                                    .padding(.leading, 24)
                                    .padding(.trailing, 24)
                                    .padding(.bottom, 8)
                                }
                            }
                            .padding(.bottom, 32)
                            
                            // Trending Scents Section
                            VStack(alignment: .leading, spacing: 0) {
                                Text("Trending Scents")
                                    .font(.appMartinaPlantijn(size: 22, weight: .regular))
                                    .foregroundColor(.appMaroon)
                                    .padding(.horizontal, 24)
                                    .padding(.bottom, 4)
                                
                                Text("Most popular fragrances right now")
                                    .font(.appSans(size: 14, weight: .regular))
                                    .foregroundColor(.appSecondaryGray)
                                    .padding(.horizontal, 24)
                                    .padding(.bottom, 16)
                                
                                if isLoadingTrending {
                                    ProgressView()
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 40)
                                } else if trendingFragrances.isEmpty {
                                    VStack(spacing: 8) {
                                        Image(systemName: "chart.line.uptrend.xyaxis")
                                            .font(.title2)
                                            .foregroundColor(.appSecondaryGray)
                                        Text("No trending data yet")
                                            .font(.appSubheadline)
                                            .foregroundColor(.appSecondaryGray)
                                        Text("Start viewing and saving fragrances to see what's trending")
                                            .font(.appCaption)
                                            .foregroundColor(.appSecondaryGray)
                                            .multilineTextAlignment(.center)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 20)
                                    .padding(.horizontal, 24)
                                } else {
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 16) {
                                            ForEach(trendingFragrances) { fragrance in
                                                NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                                                    TrendingFragranceCard(fragrance: fragrance)
                                                }
                                                .buttonStyle(PlainButtonStyle())
                                            }
                                        }
                                        .padding(.leading, 24)
                                        .padding(.trailing, 24)
                                        .padding(.bottom, 8)
                                    }
                                }
                            }
                            .padding(.bottom, 32)
                        }
                        
                        // Bottom padding for breathing room
                        Spacer()
                            .frame(height: 40)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .overlay(alignment: .bottomTrailing) {
            // Floating Retake Quiz Button - pinned to screen, doesn't block content
            if !isLoadingQuiz && !quizService.recommendations.isEmpty {
                        Button(action: {
                            showQuiz = true
                        }) {
                    Text("Retake Quiz")
                        .font(.system(size: 18.4, weight: .semibold, design: .default)) // 15% larger (16 * 1.15)
                        .foregroundColor(.white)
                        .padding(.horizontal, 36.8) // 15% larger (32 * 1.15)
                        .padding(.vertical, 13.8) // 15% larger (12 * 1.15)
                        .background(Color.appMaroon)
                        .cornerRadius(30)
                        .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 4)
                }
                .padding(.trailing, 24)
                .padding(.bottom, 70) // Lower position, matching image - closer to bottom nav with breathing room
                        }
        }
        }
        .background(Color.appBeige.ignoresSafeArea(.all))
        .navigationBarHidden(true)
        .toolbarBackground(Color.appBeige, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .task {
            // Load quiz data when view appears
            await loadLatestQuizAsync()
                loadTrendingFragrances()
            }
        .onChange(of: quizService.recommendations.count) { oldCount, newCount in
            // Debug: Log when recommendations change
            print("HomeView: Recommendations count changed from \(oldCount) to \(newCount)")
            }
            .sheet(isPresented: $showQuiz) {
                QuizView()
            }
            .onChange(of: showQuiz) { oldValue, newValue in
                if !newValue {
                    // Quiz was dismissed, reload recommendations
                Task {
                    await loadLatestQuizAsync()
                }
            }
        }
    }
    
    // MARK: - No Quiz View
    
    private var noQuizView: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles")
                .font(.system(size: 56))
                .foregroundColor(.appMaroon)
            
            Text("Discover Your Perfect Scent")
                .font(.system(size: 22, weight: .semibold, design: .default))
                .foregroundColor(.appMaroon)
                .multilineTextAlignment(.center)
            
            Text("Take our quick quiz and get personalized\nfragrance recommendations.")
                .font(.system(size: 15, weight: .regular, design: .default))
                .foregroundColor(.appSecondaryGray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            Button(action: {
                showQuiz = true
            }) {
                HStack {
                    Image(systemName: "sparkles")
                    Text("Start Quiz")
                }
                .font(.system(size: 17, weight: .semibold, design: .default))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.appMaroon)
                .cornerRadius(10)
            }
            .padding(.horizontal, 32)
            .padding(.top, 8)
        }
        .padding(.vertical, 48)
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Recommendations View
    
    private var recommendationsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Your Recommendations")
                    .font(.appTitle2)
                
                Spacer()
                
                Button(action: {
                    showQuiz = true
                }) {
                    Text("Retake Quiz")
                        .font(.appSubheadline)
                        .foregroundColor(.appMaroon)
                }
            }
            
            Text("Based on your latest quiz")
                .font(.appSubheadline)
                .foregroundColor(.secondary)
            
            VStack(spacing: 12) {
                ForEach(Array(quizService.recommendations.enumerated()), id: \.element.id) { index, fragrance in
                    NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                        FragranceHomeCard(
                            fragrance: fragrance,
                            rank: index + 1
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.6))
        .cornerRadius(16)
    }
    
    // MARK: - Trending Section
    
    private var trendingSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Trending Scents")
                .font(.appTitle2)
            
            Text("Most popular fragrances right now")
                .font(.appSubheadline)
                .foregroundColor(.secondary)
            
            if isLoadingTrending {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()
            } else if trendingFragrances.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    Text("No trending data yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Start viewing and saving fragrances to see what's trending")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(trendingFragrances) { fragrance in
                            NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                                TrendingFragranceCard(fragrance: fragrance)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 4)
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.6))
        .cornerRadius(16)
    }
    
    // MARK: - Helper Methods
    
    private func loadLatestQuiz() {
        Task {
            await loadLatestQuizAsync()
        }
    }
    
    private func loadLatestQuizAsync() async {
        await MainActor.run {
            isLoadingQuiz = true
        }
            do {
                if let latestQuiz = try await quizService.fetchLatestQuiz() {
                    // Reload recommendations based on latest quiz
                    let recommendations = try await quizService.getRecommendations(
                        feelings: latestQuiz.feelings,
                        scentFamilies: latestQuiz.scentFamilies,
                        budgets: latestQuiz.budget
                    )
                await MainActor.run {
                    quizService.recommendations = recommendations
                    isLoadingQuiz = false
                    print("HomeView: Loaded \(recommendations.count) recommendations")
                }
                } else {
                await MainActor.run {
                    quizService.recommendations = []
                    isLoadingQuiz = false
                    print("HomeView: No quiz found")
                }
                }
            } catch {
                // If error, just clear recommendations
            await MainActor.run {
                quizService.recommendations = []
                isLoadingQuiz = false
            }
            print("HomeView: Failed to load latest quiz: \(error.localizedDescription)")
        }
    }
    
    private func loadTrendingFragrances() {
        Task {
            isLoadingTrending = true
            do {
                let trending = try await fragranceService.fetchTrendingFragrances(daysBack: 30, limit: 10)
                await MainActor.run {
                    trendingFragrances = trending
                    isLoadingTrending = false
                }
            } catch {
                await MainActor.run {
                    trendingFragrances = []
                    isLoadingTrending = false
                }
                // Silently fail - trending is not critical
                print("Failed to load trending fragrances: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Trending Fragrance Card

struct TrendingFragranceCard: View {
    let fragrance: Fragrance
    @EnvironmentObject var savedFragranceService: SavedFragranceService
    @State private var isSaved = false
    @State private var isLoadingSaved = false
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
        VStack(alignment: .leading, spacing: 8) {
            // Fragrance image
            AsyncImage(url: URL(string: fragrance.imageUrl)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                        .fill(Color.appLightGray)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
                .frame(width: 256, height: 160)
                .cornerRadius(16)
            .clipped()
            
                // Fragrance info - matching FragranceHomeCard style
                VStack(alignment: .leading, spacing: 0) {
                    // Brand (text-xs mb-1)
                Text(fragrance.brand)
                        .font(.system(size: 12, weight: .regular, design: .default))
                        .foregroundColor(.appMaroon)
                        .padding(.bottom, 4)
                    
                    // Fragrance name (font-serif text-lg mb-1)
                    Text(fragrance.name)
                        .font(.appSerif(size: 18, weight: .regular))
                        .foregroundColor(.appMaroon)
                        .lineLimit(2)
                        .padding(.bottom, 4)
                    
                    // Description (text-xs mb-2, #757575) - always show
                    Text(fragrance.description ?? "Discover this elegant fragrance")
                        .font(.system(size: 12, weight: .regular, design: .default))
                        .foregroundColor(.appSecondaryGray)
                        .lineLimit(2)
                        .padding(.bottom, 8)
                    
                    // Price and Rating row - always show
                    HStack(spacing: 0) {
                        // Price (text-base font-semibold) - always show
                        Group {
                            if let priceTier = PriceTier(rawValue: fragrance.priceTier) {
                                Text("$\(priceTier == .budget ? "100" : priceTier == .midRange ? "140" : "200")")
                                    .font(.system(size: 16, weight: .semibold, design: .default))
                                    .foregroundColor(.appMaroon)
                            } else {
                                Text("$140")
                                    .font(.system(size: 16, weight: .semibold, design: .default))
                                    .foregroundColor(.appMaroon)
                            }
                        }
                        
                        Spacer()
                        
                        // Rating (star icon w-4 h-4 + text-sm) - always show
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.appMaroon)
                                .font(.system(size: 16))
                            Text(String(format: "%.1f", fragrance.ratingValue ?? 4.0))
                                .font(.system(size: 14, weight: .regular, design: .default))
                                .foregroundColor(.appMaroon)
                    }
                }
            }
        }
            .frame(width: 256)
            .padding(16)
        .background(Color.white)
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
            
            // Heart icon on top-right of card container
            Button(action: toggleSave) {
                Image(systemName: isSaved ? "heart.fill" : "heart")
                    .foregroundColor(.appMaroon)
                    .font(.system(size: 20))
            }
            .disabled(isLoadingSaved)
            .padding(.top, 12)
            .padding(.trailing, 12)
        }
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
                // Silently handle error - could show alert if needed
                print("Error toggling save: \(error.localizedDescription)")
            }
            isLoadingSaved = false
        }
    }
}

// MARK: - Fragrance Home Card

struct FragranceHomeCard: View {
    let fragrance: Fragrance
    let rank: Int
    @EnvironmentObject var savedFragranceService: SavedFragranceService
    @State private var isSaved = false
    @State private var isLoadingSaved = false
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 0) {
                // Image
            AsyncImage(url: URL(string: fragrance.imageUrl)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                        .fill(Color.appLightGray)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
                .frame(width: 256, height: 160)
                .cornerRadius(16)
            .clipped()
                .padding(.bottom, 12)
            
                // Fragrance info - all details visible
                VStack(alignment: .leading, spacing: 0) {
                    // Brand with rank (text-xs mb-1)
                    Text("\(rank). \(fragrance.brand)")
                        .font(.system(size: 12, weight: .regular, design: .default))
                        .foregroundColor(.appMaroon)
                        .padding(.bottom, 4)
                    
                    // Fragrance name (font-serif text-lg mb-1)
                Text(fragrance.name)
                        .font(.appSerif(size: 18, weight: .regular))
                        .foregroundColor(.appMaroon)
                        .lineLimit(2)
                        .padding(.bottom, 4)
                    
                    // Description (text-xs mb-2, #757575) - always show, use placeholder if missing
                    Text(fragrance.description ?? "Discover this elegant fragrance")
                        .font(.system(size: 12, weight: .regular, design: .default))
                        .foregroundColor(.appSecondaryGray)
                        .lineLimit(2)
                        .padding(.bottom, 8)
                    
                    // Price and Rating row - always show
                    HStack(spacing: 0) {
                        // Price (text-base font-semibold) - always show
                        Group {
                            if let priceTier = PriceTier(rawValue: fragrance.priceTier) {
                                Text("$\(priceTier == .budget ? "100" : priceTier == .midRange ? "140" : "200")")
                                    .font(.system(size: 16, weight: .semibold, design: .default))
                                    .foregroundColor(.appMaroon)
                            } else {
                                Text("$140")
                                    .font(.system(size: 16, weight: .semibold, design: .default))
                                    .foregroundColor(.appMaroon)
                            }
                        }
                        
                        Spacer()
                        
                        // Rating (star icon w-4 h-4 + text-sm) - always show
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.appMaroon)
                                .font(.system(size: 16))
                            Text(String(format: "%.1f", fragrance.ratingValue ?? 4.0))
                                .font(.system(size: 14, weight: .regular, design: .default))
                                .foregroundColor(.appMaroon)
                        }
                    }
                }
            }
            .frame(width: 256)
            .padding(16)
            .background(Color.white)
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
            
            // Heart icon on top-right of card container
            Button(action: toggleSave) {
                Image(systemName: isSaved ? "heart.fill" : "heart")
                    .foregroundColor(.appMaroon)
                    .font(.system(size: 20))
            }
            .disabled(isLoadingSaved)
            .padding(.top, 12)
            .padding(.trailing, 12)
        }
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
                // Silently handle error - could show alert if needed
                print("Error toggling save: \(error.localizedDescription)")
            }
            isLoadingSaved = false
        }
    }
}

#Preview {
    HomeView(selectedTab: .constant(0))
        .environmentObject(AuthService())
        .environmentObject(QuizService())
        .environmentObject(FragranceService())
        .environmentObject(SavedFragranceService())
}

