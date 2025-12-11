import SwiftUI

struct SearchView: View {
    @EnvironmentObject var fragranceService: FragranceService
    @EnvironmentObject var savedFragranceService: SavedFragranceService
    @State private var searchText = ""
    @State private var searchResults: [Fragrance] = []
    @State private var isSearching = false
    @State private var showError = false
    @State private var errorMessage: String?
    
    // Animated placeholder text state
    @State private var placeholderText = ""
    @State private var currentTextIndex = 0
    @State private var animationTask: Task<Void, Never>?
    
    // Search task for cancellation
    @State private var searchTask: Task<Void, Never>?
    
    private let searchTexts = [
        "Chance Eau Splendide",
        "Cheirosa '62",
        "PHLUR Missing Person",
        "DedCool Xtra Milk",
        "Burberry Goddess"
    ]
    
    // Filter states
    @State private var selectedScentFamilies: Set<String> = []
    @State private var selectedAccords: Set<String> = []
    @State private var selectedBrands: Set<String> = []
    @State private var selectedPriceTiers: Set<Int> = []
    @State private var selectedGenders: Set<String> = []
    @State private var selectedRatings: Set<Double> = []
    
    // Dropdown states
    @State private var openDropdown: FilterType? = nil
    @State private var buttonFrames: [FilterType: CGRect] = [:]
    @State private var showFilters = false
    
    // Available options - matching SavedListView
    private let allScentOptions = ["Citrus", "Woody", "Floral", "Sweet", "Fresh", "Spicy", "Oriental", "Aquatic", "Gourmand", "Aromatic"]
    private let allAccords = [
        "Woody", "Citrus", "Fresh Spicy", "White Floral", "Aromatic", "Fruity",
        "Sweet", "Warm Spicy", "Floral", "Musky", "Powdery", "Fresh", "Leather",
        "Green", "Oud", "Rose", "Amber", "Ozonic", "Aquatic", "Vanilla", "Earthy",
        "Tropical", "Cinnamon", "Soapy", "Violet", "Metallic", "Mineral", "Coffee",
        "Marine", "Aldehydic", "Nutty", "Rubber", "Paper", "Lavender", "Vinyl",
        "Animalic", "Yellow Floral", "Mossy", "Cannabis", "Soft Spicy", "Balsamic", "Smoky"
    ]
    private let allPriceOptions = ["$", "$$", "$$$"]
    private let allGenderOptions = ["Unisex", "Men", "Women"]
    private let allRatingOptions = ["3+ ★", "3.5+ ★", "4+ ★", "4.5+ ★", "5 ★"]
    
    // Get unique brands from all fragrances
    private var uniqueBrands: [String] {
        Array(Set(fragranceService.fragrances.map { $0.brand })).sorted()
    }
    
    // MARK: - Rating Helpers
    
    private func ratingThreshold(for option: String) -> Double? {
        switch option {
        case "3+ ★": return 3.0
        case "3.5+ ★": return 3.5
        case "4+ ★": return 4.0
        case "4.5+ ★": return 4.5
        case "5 ★": return 5.0
        default: return nil
        }
    }
    
    private func ratingLabel(for threshold: Double) -> String {
        switch threshold {
        case 3.0: return "3+ ★"
        case 3.5: return "3.5+ ★"
        case 4.0: return "4+ ★"
        case 4.5: return "4.5+ ★"
        case 5.0: return "5 ★"
        default: return String(format: "%.1f", threshold)
        }
    }
    
    var hasActiveFilters: Bool {
        !selectedScentFamilies.isEmpty ||
        !selectedAccords.isEmpty ||
        !selectedBrands.isEmpty ||
        !selectedPriceTiers.isEmpty ||
        !selectedGenders.isEmpty ||
        !selectedRatings.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color.appBeige
                    .ignoresSafeArea(.all)
                
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(spacing: 0) {
                            searchBar
                            filterButtonsSection
                            activeFiltersView
                            resultsSection
                        }
                    }
                }
                
                // Dropdown overlay - positioned below the selected filter button
                dropdownOverlay
            }
            .coordinateSpace(name: "SearchViewSpace")
        }
        .navigationBarHidden(true)
        .onAppear {
            startTypingAnimation()
            // Load fragrances if needed
            if fragranceService.fragrances.isEmpty {
                Task {
                    try? await fragranceService.fetchAllFragrances()
                }
            }
        }
        .onDisappear {
            // Cancel animation and search tasks when view disappears
            animationTask?.cancel()
            animationTask = nil
            searchTask?.cancel()
            searchTask = nil
        }
        .onChange(of: searchText) { oldValue, newValue in
            // Cancel any ongoing search task
            searchTask?.cancel()
            
            if newValue.isEmpty && !hasActiveFilters {
                searchResults = []
                // Restart animation when search text is cleared
                if oldValue != "" {
                    startTypingAnimation()
                }
            } else {
                // Stop animation when user starts typing
                animationTask?.cancel()
                animationTask = nil
                performSearch()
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
        .sheet(isPresented: $showFilters) {
            FilterSheet(
                selectedScentFamilies: $selectedScentFamilies,
                selectedAccords: $selectedAccords,
                selectedBrands: $selectedBrands,
                selectedPriceTiers: $selectedPriceTiers,
                selectedGenders: $selectedGenders,
                selectedRatings: $selectedRatings,
                allScentOptions: allScentOptions,
                allAccords: allAccords,
                allBrands: uniqueBrands,
                allPriceOptions: allPriceOptions,
                allGenderOptions: allGenderOptions,
                allRatingOptions: allRatingOptions,
                ratingThreshold: ratingThreshold(for:),
                onApply: {
                    showFilters = false
                    performSearch()
                },
                onClear: {
                    selectedScentFamilies.removeAll()
                    selectedAccords.removeAll()
                    selectedBrands.removeAll()
                    selectedPriceTiers.removeAll()
                    selectedGenders.removeAll()
                    selectedRatings.removeAll()
                    performSearch()
                }
            )
        }
    }
    
    // MARK: - Search Bar
    
    private var searchBar: some View {
        ZStack(alignment: .trailing) {
            TextField("", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
                .autocapitalization(.none)
                .autocorrectionDisabled()
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .padding(.trailing, 48)
                .background(Color.white)
                .cornerRadius(30)
                .foregroundColor(.appMaroon)
                .accentColor(.appMaroon)
                .font(.system(size: 16, weight: .regular, design: .default))
                .overlay(
                    // Animated placeholder
                    HStack {
                        if searchText.isEmpty {
                            Text(placeholderText.isEmpty ? "" : placeholderText)
                                .foregroundColor(.appMaroon)
                                .font(.system(size: 16, weight: .regular, design: .default))
                                .padding(.leading, 16)
                        }
                        Spacer()
                    }
                )
            
            Image(systemName: "magnifyingglass")
                .foregroundColor(.appMaroon)
                .font(.system(size: 20))
                .padding(.trailing, 16)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 16) // Matches spacing below filter buttons
    }
    
    // MARK: - Filter Buttons Section
    
    // Helper function to check if a filter is active
    private func isFilterActive(_ type: FilterType) -> Bool {
        switch type {
        case .scent:
            return !selectedScentFamilies.isEmpty
        case .note:
            return !selectedAccords.isEmpty
        case .brand:
            return !selectedBrands.isEmpty
        case .price:
            return !selectedPriceTiers.isEmpty
        case .gender:
            return !selectedGenders.isEmpty
        case .rating:
            return !selectedRatings.isEmpty
        }
    }
    
    private var filterButtonsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterDropdownButton(
                    title: "Scent",
                    filterType: .scent,
                    isOpen: openDropdown == .scent,
                    isActive: isFilterActive(.scent),
                    onTap: {
                        openDropdown = openDropdown == .scent ? nil : .scent
                    }
                )
                
                FilterDropdownButton(
                    title: "Notes",
                    filterType: .note,
                    isOpen: openDropdown == .note,
                    isActive: isFilterActive(.note),
                    onTap: {
                        openDropdown = openDropdown == .note ? nil : .note
                    }
                )
                
                FilterDropdownButton(
                    title: "Brand",
                    filterType: .brand,
                    isOpen: openDropdown == .brand,
                    isActive: isFilterActive(.brand),
                    onTap: {
                        openDropdown = openDropdown == .brand ? nil : .brand
                    }
                )
                
                FilterDropdownButton(
                    title: "Gender",
                    filterType: .gender,
                    isOpen: openDropdown == .gender,
                    isActive: isFilterActive(.gender),
                    onTap: {
                        openDropdown = openDropdown == .gender ? nil : .gender
                    }
                )
                
                FilterDropdownButton(
                    title: "Price",
                    filterType: .price,
                    isOpen: openDropdown == .price,
                    isActive: isFilterActive(.price),
                    onTap: {
                        openDropdown = openDropdown == .price ? nil : .price
                    }
                )
                
                FilterDropdownButton(
                    title: "Rating",
                    filterType: .rating,
                    isOpen: openDropdown == .rating,
                    isActive: isFilterActive(.rating),
                    onTap: {
                        openDropdown = openDropdown == .rating ? nil : .rating
                    }
                )
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 8) // Tighter spacing to active filter chips
        }
        .onPreferenceChange(FilterButtonFrameKey.self) { frames in
            buttonFrames = frames
        }
    }
    
    // MARK: - Results Section
    
    @ViewBuilder
    private var resultsSection: some View {
        if isSearching {
            ProgressView()
                .scaleEffect(1.5)
                .padding(.top, 40)
        } else if searchText.isEmpty && !hasActiveFilters {
            emptySearchState
        } else if searchResults.isEmpty {
            noResultsState
        } else {
            searchResultsList
        }
    }
    
    // MARK: - Active Filters View
    
    @ViewBuilder
    private var activeFiltersView: some View {
        if hasActiveFilters {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(selectedScentFamilies), id: \.self) { scent in
                        ActiveFilterChip(
                            text: scent,
                            onRemove: {
                                selectedScentFamilies.remove(scent)
                                performSearch()
                            }
                        )
                    }
                    
                    ForEach(Array(selectedAccords), id: \.self) { accord in
                        ActiveFilterChip(
                            text: accord,
                            onRemove: {
                                selectedAccords.remove(accord)
                                performSearch()
                            }
                        )
                    }
                    
                    ForEach(Array(selectedBrands), id: \.self) { brand in
                        ActiveFilterChip(
                            text: brand,
                            onRemove: {
                                selectedBrands.remove(brand)
                                performSearch()
                            }
                        )
                    }
                    
                    ForEach(Array(selectedPriceTiers), id: \.self) { tier in
                        ActiveFilterChip(
                            text: tier == 1 ? "$" : tier == 2 ? "$$" : "$$$",
                            onRemove: {
                                selectedPriceTiers.remove(tier)
                                performSearch()
                            }
                        )
                    }
                    
                    ForEach(Array(selectedGenders), id: \.self) { gender in
                        ActiveFilterChip(
                            text: gender,
                            onRemove: {
                                selectedGenders.remove(gender)
                                performSearch()
                            }
                        )
                    }
                    
                    ForEach(Array(selectedRatings), id: \.self) { threshold in
                        ActiveFilterChip(
                            text: ratingLabel(for: threshold),
                            onRemove: {
                                selectedRatings.remove(threshold)
                                performSearch()
                            }
                        )
                    }
                }
                .padding(.horizontal, 24)
            }
            .padding(.top, 0) // Keep them close to filter labels
            .padding(.bottom, 16) // Keep space before results
        }
    }
    
    // MARK: - Dropdown Overlay
    
    @ViewBuilder
    private var dropdownOverlay: some View {
        if let dropdown = openDropdown, let buttonFrame = buttonFrames[dropdown] {
            GeometryReader { geometry in
                ZStack(alignment: .topLeading) {
                    // Backdrop to close dropdown
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            openDropdown = nil
                        }
                    
                    // Dropdown menu positioned below the selected filter button
                    dropdownMenu(for: dropdown, buttonFrame: buttonFrame, geometry: geometry)
                }
            }
        }
    }
    
    private func dropdownMenu(for dropdown: FilterType, buttonFrame: CGRect, geometry: GeometryProxy) -> some View {
        let containerFrame = geometry.frame(in: .named("SearchViewSpace"))
        let options = getOptions(for: dropdown)
        
        // Make dropdown a bit wider than the chip, but still elegant
        let dropdownWidth = min(max(buttonFrame.width + 60, 150), 220)
        
        // Approximate row height (for long lists)
        let rowHeight: CGFloat = 32
        let maxHeight: CGFloat = 200
        
        // NEW: define which filters should use the compact, non-scrollable layout
        let compactFilters: [FilterType] = [.price, .gender, .rating]
        
        return VStack(alignment: .leading, spacing: 0) {
            
            // 🔥 Compact dropdowns for PRICE, GENDER, RATING
            if compactFilters.contains(dropdown) {
                
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(options, id: \.self) { option in
                        dropdownOptionButton(dropdown: dropdown, option: option)
                        
                        if option != options.last {
                            Divider()
                                .background(Color(hex: "E8E8E8"))
                        }
                    }
                }
                // No ScrollView
                // No fixed height
                // The container auto-sizes perfectly around the options
                
            } else {
                
                // Long dropdowns for: SCENT, NOTE, BRAND
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(options, id: \.self) { option in
                            dropdownOptionButton(dropdown: dropdown, option: option)
                            
                            if option != options.last {
                                Divider()
                                    .background(Color(hex: "E8E8E8"))
                            }
                        }
                    }
                }
                .frame(
                    maxHeight: min(CGFloat(options.count) * rowHeight, maxHeight)
                )
            }
        }
        .frame(width: dropdownWidth, alignment: .leading)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 16, x: 0, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(hex: "E8E8E8"), lineWidth: 1)
        )
        .offset(
            x: buttonFrame.minX - containerFrame.minX,
            y: buttonFrame.maxY - containerFrame.minY + 6
        )
        .zIndex(200)
    }
    
    private func dropdownOptionButton(dropdown: FilterType, option: String) -> some View {
        Button(action: {
            handleOptionSelection(dropdown: dropdown, option: option)
        }) {
            HStack(spacing: 8) {
                Text(option)
                    .font(.system(size: 13, weight: .regular, design: .default))
                    .foregroundColor(.appMaroon)
                    .lineLimit(1)
                
                Spacer()
                
                if isOptionSelected(dropdown: dropdown, option: option) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11))
                        .foregroundColor(.appMaroon)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .background(isOptionSelected(dropdown: dropdown, option: option) ? Color.appBeige.opacity(0.3) : Color.clear)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Animated Placeholder
    
    private func startTypingAnimation() {
        // Cancel any existing animation task
        animationTask?.cancel()
        
        let typingSpeed: TimeInterval = 0.05 // 50ms per character for smoother typing
        let pauseTime: TimeInterval = 2.0 // 2 seconds pause before deleting
        let deleteSpeed: TimeInterval = 0.03 // 30ms per character for faster deletion
        
        animationTask = Task { @MainActor in
            while !Task.isCancelled {
                let currentText = searchTexts[currentTextIndex]
                
                // Type out the text character by character
                for i in 0...currentText.count {
                    guard !Task.isCancelled && searchText.isEmpty else { return }
                    
                    withAnimation(.linear(duration: typingSpeed)) {
                        placeholderText = String(currentText.prefix(i))
                    }
                    
                    try? await Task.sleep(nanoseconds: UInt64(typingSpeed * 1_000_000_000))
                }
                
                // Pause before deleting
                guard !Task.isCancelled && searchText.isEmpty else { return }
                try? await Task.sleep(nanoseconds: UInt64(pauseTime * 1_000_000_000))
                
                // Delete character by character for smoother animation
                let textToDelete = placeholderText
                for i in (0..<textToDelete.count).reversed() {
                    guard !Task.isCancelled && searchText.isEmpty else { return }
                    
                    withAnimation(.linear(duration: deleteSpeed)) {
                        placeholderText = String(textToDelete.prefix(i))
                    }
                    
                    try? await Task.sleep(nanoseconds: UInt64(deleteSpeed * 1_000_000_000))
                }
                
                // Move to next text
                guard !Task.isCancelled && searchText.isEmpty else { return }
                currentTextIndex = (currentTextIndex + 1) % searchTexts.count
                
                // Small delay before starting next text
                try? await Task.sleep(nanoseconds: UInt64(0.2 * 1_000_000_000))
            }
        }
    }
    
    // MARK: - Empty Search State
    
    private var emptySearchState: some View {
        VStack(spacing: 0) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.appMaroon.opacity(0.6))
                .padding(.bottom, 20)
            
            Text("Search Fragrances")
                .font(.appTitle2)
                .padding(.bottom, 20)
            
            Text("Search by name, brand, accord, or scent family")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.bottom, 20)
            
            Button(action: { showFilters = true }) {
                HStack {
                    Image(systemName: "slider.horizontal.3")
                    Text("Filter Results")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.appMaroon)
                .cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, 40)
    }
    
    // MARK: - No Results State
    
    private var noResultsState: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.appMaroon.opacity(0.6))
            
            Text("No Results Found")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Try adjusting your search or filters")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            if hasActiveFilters {
                Button(action: {
                    selectedScentFamilies.removeAll()
                    selectedAccords.removeAll()
                    selectedBrands.removeAll()
                    selectedPriceTiers.removeAll()
                    selectedGenders.removeAll()
                    selectedRatings.removeAll()
                    performSearch()
                }) {
                    Text("Clear All Filters")
                        .font(.headline)
                        .foregroundColor(.appMaroon)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.white)
                        .cornerRadius(12)
                }
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, 40)
    }
    
    // MARK: - Search Results List
    
    private var searchResultsList: some View {
        VStack(spacing: 16) {
            ForEach(Array(searchResults.enumerated()), id: \.element.id) { index, fragrance in
                NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                    SearchResultCard(fragrance: fragrance, rank: index + 1)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 100)
    }
    
    // MARK: - Helper Methods
    
    private func performSearch() {
        // Cancel any existing search task
        searchTask?.cancel()
        
        // Create new search task
        searchTask = Task {
            // Check if task was cancelled
            guard !Task.isCancelled else { return }
            
            await MainActor.run {
                isSearching = true
            }
            
            do {
                let query = searchText.isEmpty ? nil : searchText
                let priceTiers = selectedPriceTiers.isEmpty ? nil : Array(selectedPriceTiers)
                let genders = selectedGenders.isEmpty ? nil : Array(selectedGenders.map { $0.lowercased() })
                let accords = selectedAccords.isEmpty ? nil : Array(selectedAccords.map { $0.lowercased() })
                let scentFamilies = selectedScentFamilies.isEmpty ? nil : Array(selectedScentFamilies)
                
                let results = try await fragranceService.searchAndFilterFragrances(
                    query: query,
                    priceTiers: priceTiers,
                    genders: genders,
                    accords: accords,
                    scentFamilies: scentFamilies
                )
                
                // Check if task was cancelled before processing results
                guard !Task.isCancelled else { return }
                
                // Apply brand and rating filters client-side
                var filteredResults = results
                
                if !selectedBrands.isEmpty {
                    filteredResults = filteredResults.filter { fragrance in
                        selectedBrands.contains(fragrance.brand)
                    }
                }
                
                if !selectedRatings.isEmpty {
                    // We only ever keep one threshold, but use max() to be safe
                    if let threshold = selectedRatings.max() {
                        filteredResults = filteredResults.filter { fragrance in
                            guard let rating = fragrance.ratingValue else { return false }
                            
                            if threshold == 5.0 {
                                // 5 means "only perfect 5.0"
                                return rating == 5.0
                            } else {
                                // All others are "rating >= threshold"
                                return rating >= threshold
                            }
                        }
                    }
                }
                
                await MainActor.run {
                    guard !Task.isCancelled else { return }
                    searchResults = filteredResults
                    isSearching = false
                }
            } catch {
                await MainActor.run {
                    guard !Task.isCancelled else { return }
                    errorMessage = error.localizedDescription
                    showError = true
                    isSearching = false
                }
            }
        }
    }
    
    // MARK: - Dropdown Helpers
    
    private func getOptions(for dropdown: FilterType) -> [String] {
        switch dropdown {
        case .scent:
            return allScentOptions
        case .note:
            return allAccords
        case .brand:
            return uniqueBrands
        case .price:
            return allPriceOptions
        case .gender:
            return allGenderOptions
        case .rating:
            return allRatingOptions
        }
    }
    
    private func isOptionSelected(dropdown: FilterType, option: String) -> Bool {
        switch dropdown {
        case .scent:
            return selectedScentFamilies.contains(option)
        case .note:
            return selectedAccords.contains(option)
        case .brand:
            return selectedBrands.contains(option)
        case .price:
            let tier = option == "$" ? 1 : option == "$$" ? 2 : 3
            return selectedPriceTiers.contains(tier)
        case .gender:
            return selectedGenders.contains(option)
        case .rating:
            if let threshold = ratingThreshold(for: option) {
                return selectedRatings.contains(threshold)
            }
            return false
        }
    }
    
    private func handleOptionSelection(dropdown: FilterType, option: String) {
        switch dropdown {
        case .scent:
            if selectedScentFamilies.contains(option) {
                selectedScentFamilies.remove(option)
            } else {
                selectedScentFamilies.insert(option)
            }
        case .note:
            if selectedAccords.contains(option) {
                selectedAccords.remove(option)
            } else {
                selectedAccords.insert(option)
            }
        case .brand:
            if selectedBrands.contains(option) {
                selectedBrands.remove(option)
            } else {
                selectedBrands.insert(option)
            }
        case .price:
            let tier = option == "$" ? 1 : option == "$$" ? 2 : 3
            if selectedPriceTiers.contains(tier) {
                selectedPriceTiers.remove(tier)
            } else {
                selectedPriceTiers.insert(tier)
            }
        case .gender:
            if selectedGenders.contains(option) {
                selectedGenders.remove(option)
            } else {
                selectedGenders.insert(option)
            }
        case .rating:
            if let threshold = ratingThreshold(for: option) {
                if selectedRatings.contains(threshold) {
                    // Tapping the same threshold again clears it
                    selectedRatings.removeAll()
                } else {
                    // Only keep this one threshold active
                    selectedRatings = [threshold]
                }
            }
        }
        performSearch()
    }
}

// MARK: - Active Filter Chip

struct ActiveFilterChip: View {
    let text: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 8) {
            Text(text)
                .font(.system(size: 14, weight: .regular, design: .default))
                .foregroundColor(.appMaroon)
            
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 12))
                    .foregroundColor(.appMaroon)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white)
        .cornerRadius(30)
    }
}

// MARK: - Search Result Card

struct SearchResultCard: View {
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
                .frame(width: 96, height: 128)
                .cornerRadius(16)
                .clipped()
                
                // Fragrance info
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(rank). \(fragrance.brand)")
                        .font(.system(size: 12, weight: .regular, design: .default))
                        .foregroundColor(.appMaroon)
                    
                    Text(fragrance.name)
                        .font(.system(size: 20, weight: .regular, design: .serif))
                        .foregroundColor(.appMaroon)
                        .lineLimit(2)
                    
                    if let description = fragrance.description {
                        Text(description)
                            .font(.system(size: 14, weight: .regular, design: .default))
                            .foregroundColor(.appSecondaryGray)
                            .lineLimit(2)
                    }
                    
                    HStack(spacing: 0) {
                        // Price
                        if let priceTier = PriceTier(rawValue: fragrance.priceTier) {
                            Text("$\(priceTier == .budget ? "100" : priceTier == .midRange ? "140" : "200")")
                                .font(.system(size: 18, weight: .semibold, design: .default))
                                .foregroundColor(.appMaroon)
                        }
                        
                        Spacer()
                        
                        // Rating
                        if let rating = fragrance.ratingValue {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.appMaroon)
                                    .font(.system(size: 16))
                                Text(String(format: "%.1f", rating))
                                    .font(.system(size: 14, weight: .regular, design: .default))
                                    .foregroundColor(.appMaroon)
                            }
                        }
                    }
                }
                
                Spacer()
            }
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
            .buttonStyle(PlainButtonStyle())
            .allowsHitTesting(!isLoadingSaved)
            .opacity(isLoadingSaved ? 0.6 : 1.0)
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
                print("Error toggling save: \(error.localizedDescription)")
            }
            isLoadingSaved = false
        }
    }
}

// MARK: - Filter Sheet

struct FilterSheet: View {
    @Binding var selectedScentFamilies: Set<String>
    @Binding var selectedAccords: Set<String>
    @Binding var selectedBrands: Set<String>
    @Binding var selectedPriceTiers: Set<Int>
    @Binding var selectedGenders: Set<String>
    @Binding var selectedRatings: Set<Double>
    
    let allScentOptions: [String]
    let allAccords: [String]
    let allBrands: [String]
    let allPriceOptions: [String]
    let allGenderOptions: [String]
    let allRatingOptions: [String]
    let ratingThreshold: (String) -> Double?
    
    let onApply: () -> Void
    let onClear: () -> Void
    
    @Environment(\.dismiss) var dismiss
    
    // Helper to map price option to tier
    private func tier(for option: String) -> Int {
        switch option {
        case "$": return 1
        case "$$": return 2
        default: return 3
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Beige background
                Color.appBeige
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Scent Family Section
                        filterSection(
                            title: "SCENT",
                            options: allScentOptions,
                            isSelected: { selectedScentFamilies.contains($0) },
                            onToggle: { option in
                                if selectedScentFamilies.contains(option) {
                                    selectedScentFamilies.remove(option)
                                } else {
                                    selectedScentFamilies.insert(option)
                                }
                            }
                        )
                        
                        // Notes / Accords Section
                        filterSection(
                            title: "NOTES",
                            options: allAccords,
                            isSelected: { selectedAccords.contains($0) },
                            onToggle: { option in
                                if selectedAccords.contains(option) {
                                    selectedAccords.remove(option)
                                } else {
                                    selectedAccords.insert(option)
                                }
                            }
                        )
                        
                        // Brand Section
                        filterSection(
                            title: "BRAND",
                            options: allBrands.sorted(),
                            isSelected: { selectedBrands.contains($0) },
                            onToggle: { option in
                                if selectedBrands.contains(option) {
                                    selectedBrands.remove(option)
                                } else {
                                    selectedBrands.insert(option)
                                }
                            }
                        )
                        
                        // Gender Section
                        filterSection(
                            title: "GENDER",
                            options: allGenderOptions,
                            isSelected: { selectedGenders.contains($0) },
                            onToggle: { option in
                                if selectedGenders.contains(option) {
                                    selectedGenders.remove(option)
                                } else {
                                    selectedGenders.insert(option)
                                }
                            }
                        )
                        
                        // Price Section
                        filterSection(
                            title: "PRICE",
                            options: allPriceOptions,
                            isSelected: { option in
                                let tierValue = tier(for: option)
                                return selectedPriceTiers.contains(tierValue)
                            },
                            onToggle: { option in
                                let tierValue = tier(for: option)
                                if selectedPriceTiers.contains(tierValue) {
                                    selectedPriceTiers.remove(tierValue)
                                } else {
                                    selectedPriceTiers.insert(tierValue)
                                }
                            }
                        )
                        
                        // Rating Section (single-select)
                        ratingSection()
                    }
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Clear All") {
                        onClear()
                        dismiss()
                    }
                    .foregroundColor(.appMaroon)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Apply") {
                        onApply()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(.appMaroon)
                }
            }
        }
    }
    
    // MARK: - Helper Views
    
    private func filterSection(
        title: String,
        options: [String],
        isSelected: @escaping (String) -> Bool,
        onToggle: @escaping (String) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Section header
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.appMaroon.opacity(0.8))
                .padding(.leading, 24)
                .padding(.top, 8)
                .padding(.bottom, 8)
            
            // White card with options
            VStack(spacing: 0) {
                ForEach(options, id: \.self) { option in
                    Button(action: {
                        onToggle(option)
                    }) {
                        HStack {
                            Text(option)
                                .foregroundColor(.appMaroon)
                            Spacer()
                            if isSelected(option) {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.appMaroon)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    if option != options.last {
                        Divider()
                            .background(Color(hex: "E8E8E8"))
                    }
                }
            }
            .background(Color.white)
            .cornerRadius(16)
            .padding(.horizontal, 24)
        }
    }
    
    private func ratingSection() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Section header
            Text("RATING")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.appMaroon.opacity(0.8))
                .padding(.leading, 24)
                .padding(.top, 8)
                .padding(.bottom, 8)
            
            // White card with rating options
            VStack(spacing: 0) {
                ForEach(allRatingOptions, id: \.self) { option in
                    if let threshold = ratingThreshold(option) {
                        let isSelected = selectedRatings.contains(threshold)
                        Button(action: {
                            if isSelected {
                                // Tapping the active one clears it
                                selectedRatings.removeAll()
                            } else {
                                // Only keep this one threshold active
                                selectedRatings = [threshold]
                            }
                        }) {
                            HStack {
                                Text(option)
                                    .foregroundColor(.appMaroon)
                                Spacer()
                                if isSelected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.appMaroon)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        if option != allRatingOptions.last {
                            Divider()
                                .background(Color(hex: "E8E8E8"))
                        }
                    }
                }
            }
            .background(Color.white)
            .cornerRadius(16)
            .padding(.horizontal, 24)
        }
    }
}

#Preview {
    SearchView()
        .environmentObject(FragranceService())
        .environmentObject(SavedFragranceService())
}
