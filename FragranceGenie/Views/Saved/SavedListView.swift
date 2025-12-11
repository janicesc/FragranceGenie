import SwiftUI

struct SavedListView: View {
    @EnvironmentObject var savedFragranceService: SavedFragranceService
    @EnvironmentObject var fragranceService: FragranceService
    @Binding var selectedTab: Int
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false
    
    // Search state
    @State private var searchText = ""
    @State private var isSearching = false
    
    // Filter states
    @State private var selectedScentFamilies: Set<String> = []
    @State private var selectedAccords: Set<String> = []
    @State private var selectedBrands: Set<String> = []
    @State private var selectedPriceTiers: Set<Int> = []
    @State private var selectedGenders: Set<String> = []
    @State private var selectedRatings: Set<Double> = []
    
    // Dropdown states - track which dropdown is open
    @State private var openDropdown: FilterType? = nil
    @State private var buttonFrames: [FilterType: CGRect] = [:]
    
    // Available options - matching saved-screen.tsx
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
    
    // Dropdown states - track which dropdown is open
    @State private var showFilters = false
    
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
    
    // Get unique brands from saved fragrances
    private var uniqueBrands: [String] {
        Array(Set(savedFragranceService.savedFragrances.map { $0.brand })).sorted()
    }
    
    // Filtered fragrances - apply search and filters
    private var filteredFragrances: [Fragrance] {
        var fragrances = savedFragranceService.savedFragrances
        
        // Apply search query
        if !searchText.isEmpty {
            let lowerQuery = searchText.lowercased()
            fragrances = fragrances.filter { fragrance in
                if fragrance.name.lowercased().contains(lowerQuery) {
                    return true
                }
                if fragrance.brand.lowercased().contains(lowerQuery) {
                    return true
                }
                let allNotes = fragrance.allNotes.map { $0.lowercased() }
                if allNotes.contains(where: { $0.contains(lowerQuery) }) {
                    return true
                }
                let fragranceAccords = fragrance.accords.map { $0.lowercased() }
                if fragranceAccords.contains(where: { $0.contains(lowerQuery) }) {
                    return true
                }
                return false
            }
        }
        
        // Filter by scent families (Scent)
        if !selectedScentFamilies.isEmpty {
            fragrances = fragrances.filter { fragrance in
                let fragranceAccords = fragrance.accords.map { $0.capitalized }
                return selectedScentFamilies.contains { scentName in
                    // Map scent names to accords
                    let scentAccords = mapScentToAccords(scentName)
                    return scentAccords.contains { accord in
                        fragranceAccords.contains(accord)
                    }
                }
            }
        }
        
        // Filter by accords (Note)
        if !selectedAccords.isEmpty {
            fragrances = fragrances.filter { fragrance in
                let fragranceAccords = fragrance.accords.map { $0.capitalized }
                return selectedAccords.contains { accord in
                    fragranceAccords.contains(accord)
                }
            }
        }
        
        // Filter by brands
        if !selectedBrands.isEmpty {
            fragrances = fragrances.filter { fragrance in
                selectedBrands.contains(fragrance.brand)
            }
        }
        
        // Filter by price tiers
        if !selectedPriceTiers.isEmpty {
            fragrances = fragrances.filter { fragrance in
                selectedPriceTiers.contains(fragrance.priceTier)
            }
        }
        
        // Filter by gender
        if !selectedGenders.isEmpty {
            fragrances = fragrances.filter { fragrance in
                let fragranceGender = fragrance.gender?.capitalized ?? "Unisex"
                return selectedGenders.contains(fragranceGender)
            }
        }
        
        // Filter by ratings (threshold-based)
        if !selectedRatings.isEmpty {
            // We only ever keep one threshold, but use max() to be safe
            if let threshold = selectedRatings.max() {
                fragrances = fragrances.filter { fragrance in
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
        
        return fragrances
    }
    
    // Helper to map scent names to accords
    private func mapScentToAccords(_ scentName: String) -> [String] {
        switch scentName.lowercased() {
        case "citrus":
            return ["Citrus"]
        case "woody":
            return ["Woody"]
        case "floral":
            return ["Floral", "White Floral", "Yellow Floral", "Rose", "Violet"]
        case "sweet":
            return ["Sweet", "Vanilla"]
        case "fresh":
            return ["Fresh", "Fresh Spicy", "Ozonic", "Aquatic", "Marine"]
        case "spicy":
            return ["Spicy", "Fresh Spicy", "Warm Spicy", "Soft Spicy", "Cinnamon"]
        case "oriental":
            return ["Amber", "Oud", "Balsamic"]
        case "aquatic":
            return ["Aquatic", "Marine", "Ozonic"]
        case "gourmand":
            return ["Vanilla", "Coffee", "Nutty"]
        case "aromatic":
            return ["Aromatic", "Lavender"]
        default:
            return []
        }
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
                            contentSection
                        }
                    }
                }
                
                // Dropdown overlay - positioned below the selected filter button
                dropdownOverlay
            }
            .coordinateSpace(name: "SearchViewSpace")
        }
        .navigationBarHidden(true)
        .opacity(1.0)
        .refreshable {
            await loadSavedFragrances()
        }
        .onAppear {
            loadSavedFragrances()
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
                },
                onClear: {
                    selectedScentFamilies.removeAll()
                    selectedAccords.removeAll()
                    selectedBrands.removeAll()
                    selectedPriceTiers.removeAll()
                    selectedGenders.removeAll()
                    selectedRatings.removeAll()
                }
            )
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
        .onChange(of: searchText) { oldValue, newValue in
            // Search is handled in filteredFragrances computed property
        }
    }
    
    // MARK: - Search Bar
    
    private var searchBar: some View {
        ZStack(alignment: .trailing) {
            TextField("Search", text: $searchText)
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
            
            Image(systemName: "magnifyingglass")
                .foregroundColor(.appMaroon)
                .font(.system(size: 20))
                .padding(.trailing, 16)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 16)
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
            .padding(.bottom, 24)
        }
        .onPreferenceChange(FilterButtonFrameKey.self) { frames in
            buttonFrames = frames
        }
    }
    
    // MARK: - Content Section
    
    @ViewBuilder
    private var contentSection: some View {
        if isLoading {
            ProgressView()
                .scaleEffect(1.5)
                .padding(.top, 40)
        } else if filteredFragrances.isEmpty {
            emptyStateView
        } else {
            savedFragrancesList
        }
    }
    
    // MARK: - Saved Fragrances List
    
    private var savedFragrancesList: some View {
        VStack(spacing: 16) {
            ForEach(Array(filteredFragrances.enumerated()), id: \.element.id) { index, fragrance in
                NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                    SavedFragranceCard(fragrance: fragrance, rank: index + 1)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 100)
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
    
    // MARK: - Empty State View
    
    private var emptyStateView: some View {
        VStack(spacing: 0) {
            Image(systemName: "bookmark")
                .font(.system(size: 56))
                .foregroundColor(.appMaroon.opacity(0.6))
                .padding(.bottom, 20)
            
            Text("No Saved Fragrances")
                .font(.appTitle2)
                .padding(.bottom, 20)
            
            Text("Start exploring and save your favorite fragrances to see them here")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, 40)
    }
    
    // MARK: - Helper Methods
    
    private func loadSavedFragrances() {
        Task {
            isLoading = true
            do {
                try await savedFragranceService.fetchSavedFragrances()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
            isLoading = false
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
    }
}


// MARK: - Saved Fragrance Card

struct SavedFragranceCard: View {
    let fragrance: Fragrance
    let rank: Int
    @EnvironmentObject var savedFragranceService: SavedFragranceService
    @State private var isSaved = true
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
                
                // Fragrance info (no description)
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(rank). \(fragrance.brand)")
                        .font(.system(size: 12, weight: .regular, design: .default))
                        .foregroundColor(.appMaroon)
                    
                    Text(fragrance.name)
                        .font(.system(size: 20, weight: .regular, design: .serif))
                        .foregroundColor(.appMaroon)
                        .lineLimit(2)
                    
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

#Preview {
    SavedListView(selectedTab: .constant(1))
        .environmentObject(SavedFragranceService())
        .environmentObject(FragranceService())
}
