import SwiftUI

struct QuizView: View {
    @EnvironmentObject var quizService: QuizService
    @EnvironmentObject var authService: AuthService
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedGender: String? = nil
    @State private var selectedFeelings: Set<QuizConfig.Feeling> = []
    @State private var selectedScentFamilies: Set<QuizConfig.ScentFamily> = []
    @State private var selectedBudgets: Set<QuizConfig.Budget> = []
    @State private var currentStep: QuizStep = .gender
    @State private var showResults = false
    @State private var errorMessage: String?
    @State private var shouldDismiss = false
    
    enum QuizStep {
        case gender
        case feelings
        case scentFamilies
        case budget
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color.appBeige
                    .ignoresSafeArea(.all)
                
                VStack(spacing: 0) {
                    // Progress bar and step indicator - centered
                    VStack(spacing: 8) {
                        // Progress bar - 4 bars with 8px gap (gap-2)
                        HStack(spacing: 8) {
                            ForEach(1...4, id: \.self) { step in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(step <= currentStepNumber ? Color.appMaroon : Color.appDustyBlue)
                                    .frame(height: 4)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(.horizontal, 32)
                        .padding(.top, 32)
                        
                        // Step text - centered
                        Text("Step \(currentStepNumber) of 4")
                            .font(.appSans(size: 14, weight: .regular))
                            .foregroundColor(.appMaroon)
                            .frame(maxWidth: .infinity)
                    }
                    
                    // Step content
                    ScrollView {
                        VStack(spacing: 0) {
                            // Title and description - at top
                            VStack(alignment: .center, spacing: 8) {
                                Text(stepTitle)
                                    .font(.appMartinaPlantijn(size: 32, weight: .regular))
                                    .foregroundColor(.black)
                                    .textCase(.none)
                                    .lineSpacing(-6) // tighter but still readable
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                                
                                if !stepDescription.isEmpty {
                                Text(stepDescription)
                                        .font(.appSans(size: 14, weight: .regular))
                                        .foregroundColor(.appSecondaryGray)
                                    .multilineTextAlignment(.center)
                                        .frame(maxWidth: .infinity)
                                }
                            }
                            .padding(.top, 24)
                            .padding(.horizontal, 32)
                            
                            // Selection content based on step
                            VStack(spacing: 0) {
                            switch currentStep {
                                case .gender:
                                    genderSelectionView
                            case .feelings:
                                feelingsSelectionView
                            case .scentFamilies:
                                scentFamiliesSelectionView
                            case .budget:
                                budgetSelectionView
                            }
                            }
                            .padding(.top, currentStep == .gender || currentStep == .budget ? 48 : 32)
                            .padding(.horizontal, 32)
                            
                            Spacer(minLength: 120)
                        }
                    }
                    
                    // Navigation buttons at bottom
                    HStack(spacing: 16) {
                        if currentStep != .gender {
                            Button(action: previousStep) {
                                Text("Back")
                                    .font(.appSans(size: 18, weight: .medium))
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.white)
                                    .cornerRadius(30)
                            }
                        } else {
                            // Spacer to maintain button alignment when Back is hidden
                            Spacer()
                                .frame(maxWidth: .infinity)
                        }
                        
                        Button(action: nextStep) {
                                if quizService.isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.appMaroon)
                                    .cornerRadius(30)
                                } else {
                                Text(currentStep == .budget ? "Finish" : "Next")
                                    .font(.appSans(size: 18, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                            .background(canProceed ? Color.appMaroon : Color.gray)
                                    .cornerRadius(30)
                            }
                        }
                        .disabled(!canProceed || quizService.isLoading)
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 32)
                }
            }
            .navigationBarHidden(true)
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                if let error = errorMessage {
                    Text(error)
                }
            }
            .fullScreenCover(isPresented: $showResults) {
            QuizResultsView(
                onDismiss: {
                    showResults = false
                    shouldDismiss = true
                },
                onBack: {
                    // Go back to budget step
                    showResults = false
                    withAnimation {
                        currentStep = .budget
                    }
                }
            )
            }
            .onChange(of: shouldDismiss) { oldValue, newValue in
                if newValue {
                    dismiss()
                }
        }
        .onAppear {
            // Restore quiz state from pendingQuiz if available (for going back from results)
            if let pending = quizService.pendingQuiz {
                // Restore gender
                selectedGender = pending.gender
                
                // Restore feelings
                selectedFeelings = Set(pending.feelings.compactMap { QuizConfig.Feeling(rawValue: $0) })
                
                // Restore scent families
                selectedScentFamilies = Set(pending.scentFamilies.compactMap { QuizConfig.ScentFamily(rawValue: $0) })
                
                // Restore budgets
                if let budgets = pending.budgets {
                    selectedBudgets = Set(budgets.compactMap { QuizConfig.Budget(rawValue: $0) })
                }
                
                // Set to budget step (Step 4) since we're going back from results
                currentStep = .budget
            }
        }
    }
    
    // MARK: - Progress
    
    private var currentStepNumber: Int {
        switch currentStep {
        case .gender: return 1
        case .feelings: return 2
        case .scentFamilies: return 3
        case .budget: return 4
        }
    }
    
    private var stepTitle: String {
        switch currentStep {
        case .gender:
            return "Who Is This Fragrance For?"
        case .feelings:
            return "How Do You Want To Feel?"
        case .scentFamilies:
            return "What Scents Do You Enjoy?"
        case .budget:
            return "What Is Your Budget?"
        }
    }
    
    private var stepDescription: String {
        switch currentStep {
        case .gender: return ""
        case .feelings: return "Select all that apply"
        case .scentFamilies: return "Choose your favorite scent families"
        case .budget: return "Select all that apply (optional)"
        }
    }
    
    // MARK: - Validation
    
    private var canProceed: Bool {
        switch currentStep {
        case .gender: return selectedGender != nil
        case .feelings: return !selectedFeelings.isEmpty
        case .scentFamilies: return !selectedScentFamilies.isEmpty
        case .budget: return true // Budget is optional, can always proceed
        }
    }
    
    // MARK: - Gender Selection
    
    private var genderSelectionView: some View {
        VStack(spacing: 16) {
            ForEach(["For Her", "For Him", "Unisex"], id: \.self) { option in
                GenderOptionButton(
                    title: option,
                    isSelected: selectedGender == option,
                    action: {
                        selectedGender = option
                    }
                )
            }
        }
    }
    
    // MARK: - Feelings Selection
    
    private var feelingsSelectionView: some View {
        VStack(spacing: 12) {
            let feelings = QuizConfig.Feeling.allCases
            let pairs = stride(from: 0, to: feelings.count, by: 2).map {
                Array(feelings[$0..<min($0 + 2, feelings.count)])
            }
            
            ForEach(Array(pairs.enumerated()), id: \.offset) { _, pair in
                HStack(spacing: 12) {
                    ForEach(pair, id: \.self) { feeling in
                        MultiSelectOptionButton(
                            title: feeling.displayName,
                            isSelected: selectedFeelings.contains(feeling),
                            action: {
                    if selectedFeelings.contains(feeling) {
                        selectedFeelings.remove(feeling)
                    } else {
                        selectedFeelings.insert(feeling)
                                }
                            }
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Scent Families Selection
    
    private var scentFamiliesSelectionView: some View {
        VStack(spacing: 12) {
            let families = QuizConfig.ScentFamily.allCases
            let pairs = stride(from: 0, to: families.count, by: 2).map {
                Array(families[$0..<min($0 + 2, families.count)])
            }
            
            ForEach(Array(pairs.enumerated()), id: \.offset) { _, pair in
                HStack(spacing: 12) {
                    ForEach(pair, id: \.self) { family in
                        MultiSelectOptionButton(
                            title: family.displayName,
                            isSelected: selectedScentFamilies.contains(family),
                            action: {
                    if selectedScentFamilies.contains(family) {
                        selectedScentFamilies.remove(family)
                    } else {
                        selectedScentFamilies.insert(family)
                                }
                            }
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Budget Selection
    
    private var budgetSelectionView: some View {
        VStack(spacing: 16) {
            BudgetCard(
                budget: .budget,
                isSelected: selectedBudgets.contains(.budget),
                description: "Great value fragrances"
            ) {
                if selectedBudgets.contains(.budget) {
                    selectedBudgets.remove(.budget)
                } else {
                    selectedBudgets.insert(.budget)
                }
            }
            
                BudgetCard(
                budget: .midRange,
                isSelected: selectedBudgets.contains(.midRange),
                description: "Premium fragrances"
                ) {
                if selectedBudgets.contains(.midRange) {
                    selectedBudgets.remove(.midRange)
                    } else {
                    selectedBudgets.insert(.midRange)
                }
            }
            
            BudgetCard(
                budget: .luxury,
                isSelected: selectedBudgets.contains(.luxury),
                description: "Luxury niche fragrances"
            ) {
                if selectedBudgets.contains(.luxury) {
                    selectedBudgets.remove(.luxury)
                } else {
                    selectedBudgets.insert(.luxury)
                }
            }
        }
    }
    
    // MARK: - Navigation
    
    private func previousStep() {
        withAnimation {
            switch currentStep {
            case .feelings:
                currentStep = .gender
            case .scentFamilies:
                currentStep = .feelings
            case .budget:
                currentStep = .scentFamilies
            case .gender:
                break
            }
        }
    }
    
    private func nextStep() {
        if currentStep == .budget {
            submitQuiz()
        } else {
            withAnimation {
                switch currentStep {
                case .gender:
                    currentStep = .feelings
                case .feelings:
                    currentStep = .scentFamilies
                case .scentFamilies:
                    currentStep = .budget
                case .budget:
                    break
                }
            }
        }
    }
    
    private func submitQuiz() {
        Task {
            do {
                let feelings = selectedFeelings.map { $0.rawValue }
                let scentFamilies = selectedScentFamilies.map { $0.rawValue }
                let budgets = selectedBudgets.isEmpty ? nil : selectedBudgets.map { $0.rawValue }
                
                // Map gender selection to database format
                var genders: [String]? = nil
                if let gender = selectedGender {
                    switch gender {
                    case "For Her":
                        genders = ["women", "unisex"]
                    case "For Him":
                        genders = ["men", "unisex"]
                    case "Unisex":
                        genders = ["unisex"]
                    default:
                        genders = nil
                    }
                }
                
                // Use appropriate method based on authentication status
                let recommendations: [Fragrance]
                if authService.isAuthenticated {
                    recommendations = try await quizService.submitQuiz(
                        feelings: feelings,
                        scentFamilies: scentFamilies,
                        budgets: budgets
                    )
                } else {
                    // Guest mode: get recommendations without saving
                    recommendations = try await quizService.getRecommendationsWithoutAuth(
                        gender: selectedGender,
                        feelings: feelings,
                        scentFamilies: scentFamilies,
                        budgets: budgets
                    )
                }
                
                // Filter by gender if selected
                var filteredRecommendations = recommendations
                if let genders = genders {
                    filteredRecommendations = recommendations.filter { fragrance in
                        guard let fragranceGender = fragrance.gender else { return false }
                        return genders.contains(fragranceGender.lowercased())
                    }
                }
                
                // Ensure recommendations are set before showing results
                await MainActor.run {
                    // Use the filtered recommendations
                    if !filteredRecommendations.isEmpty {
                        quizService.recommendations = filteredRecommendations
                        // For guest mode, dismiss QuizView and let ContentView show QuizResultsView
                        // For authenticated users, show fullScreenCover
                        if authService.isAuthenticated {
                            showResults = true
                        } else {
                            // Guest mode: dismiss and let ContentView handle showing results
                            shouldDismiss = true
                        }
                    } else {
                        errorMessage = "Unable to fetch fragrances. Please check your internet connection and try again. If the problem persists, you may need to sign up to continue."
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to get recommendations: \(error.localizedDescription)"
                }
            }
        }
    }
}

// MARK: - Gender Option Button (Quiz 1)

struct GenderOptionButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.appSans(size: 18, weight: .regular))
                .foregroundColor(.black)
                .textCase(.none)
            .frame(maxWidth: .infinity)
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .background(isSelected ? Color.appDustyBlue.opacity(0.5) : Color.white)
            .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? Color.appDustyBlue : Color.clear, lineWidth: isSelected ? 2 : 0)
            )
                .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Multi-Select Option Button (Quiz 2 & 3)

struct MultiSelectOptionButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.appSans(size: 16, weight: .regular))
                .foregroundColor(.black)
                .textCase(.none)
            .frame(maxWidth: .infinity)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(isSelected ? Color.appDustyBlue.opacity(0.5) : Color.white)
            .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? Color.appDustyBlue : Color.clear, lineWidth: isSelected ? 2 : 0)
            )
                .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Budget Card (Quiz 4)

struct BudgetCard: View {
    let budget: QuizConfig.Budget
    let isSelected: Bool
    let description: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(budget.displayName)
                    .font(.appSans(size: 18, weight: .regular))
                    .foregroundColor(.black)
                    .textCase(.none)
                    
                Text(description)
                    .font(.appSans(size: 14, weight: .regular))
                    .foregroundColor(.black.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(isSelected ? Color.appDustyBlue.opacity(0.5) : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.appDustyBlue : Color.clear, lineWidth: isSelected ? 2 : 0)
            )
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    QuizView()
        .environmentObject(QuizService())
        .environmentObject(AuthService())
}
