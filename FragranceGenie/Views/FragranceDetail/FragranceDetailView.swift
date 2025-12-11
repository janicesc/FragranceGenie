import SwiftUI

struct FragranceDetailView: View {
    let fragrance: Fragrance
    @EnvironmentObject var savedFragranceService: SavedFragranceService
    @EnvironmentObject var fragranceService: FragranceService
    @EnvironmentObject var authService: AuthService
    @State private var isSaved = false
    @State private var isLoadingSaved = false
    @State private var showError = false
    @State private var errorMessage: String?
    
    @State private var activeNoteCategory: NoteCategory = .top
    @Environment(\.dismiss) var dismiss
    
    enum NoteCategory {
        case top, middle, base
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.appBeige
                .ignoresSafeArea(.all)
            
            VStack(spacing: 0) {
                // Hero Image with header buttons
                ZStack(alignment: .top) {
                    ZStack {
                        Color.white
                        
                AsyncImage(url: URL(string: fragrance.imageUrl)) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                                    .fill(Color.white)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 50))
                                    .foregroundColor(.gray)
                            )
                    case .success(let image):
                        image
                            .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    case .failure:
                        Rectangle()
                                    .fill(Color.white)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 50))
                                    .foregroundColor(.gray)
                            )
                    @unknown default:
                        EmptyView()
                    }
                }
                    }
                    .frame(maxWidth: .infinity, minHeight: 384, maxHeight: 384)
                .clipped()
                    
                    // Header buttons - positioned at corners
                    VStack {
                        HStack {
                            Button(action: {
                                dismiss()
                            }) {
                                Image(systemName: "arrow.left")
                                    .foregroundColor(.black)
                                    .font(.system(size: 16))
                                    .frame(width: 36, height: 36)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                            }
                            
                            Spacer()
                            
                            Button(action: toggleSave) {
                                Image(systemName: isSaved ? "heart.fill" : "heart")
                                    .foregroundColor(.black)
                                    .font(.system(size: 16))
                                    .frame(width: 36, height: 36)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                            }
                            .disabled(isLoadingSaved)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        Spacer()
                    }
                }
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                
                        // Brand and Name
                        Text(fragrance.brand)
                            .font(.appSubheadline)
                            .foregroundColor(.appSecondaryGray)
                            .padding(.top, -3)
                        
                        Text(fragrance.name)
                            .font(.appLargeTitle)
                            .foregroundColor(.appMaroon)
                            .padding(.top, -1)
                        
                        // Description
                        if let description = fragrance.description {
                            Text(description)
                                .font(.appBody)
                                .foregroundColor(.appMaroon)
                                .padding(.top, 3)
                        }
                        
                        // Rating, Reviews, Price Range, Gender
                        HStack(spacing: 8) {
                            // Star rating
                            if let rating = fragrance.ratingValue {
                                HStack(spacing: 2) {
                                    ForEach(0..<5) { index in
                                        Image(systemName: index < Int(rating) ? "star.fill" : "star")
                                            .foregroundColor(.appMaroon)
                                            .font(.system(size: 16))
                                    }
                                }
                                
                                Text("\(String(format: "%.1f", rating))/5")
                                    .font(.appSubheadline)
                                    .foregroundColor(.appMaroon)
                                
                                if let count = fragrance.ratingCount {
                                    Text("(\(count) reviews)")
                                        .font(.appSubheadline)
                                        .foregroundColor(.appSecondaryGray)
                                } else {
                                    Text("(reviews)")
                                        .font(.appSubheadline)
                                        .foregroundColor(.appSecondaryGray)
                                }
                            }
                            
                            // Price range
                            Text(fragrance.priceTierDisplay)
                                .font(.appSubheadline)
                                .foregroundColor(.appMaroon)
                            
                            // Gender
                            if let gender = fragrance.gender {
                                Text(gender.capitalized)
                                    .font(.appSubheadline)
                                    .foregroundColor(.appSecondaryGray)
                        }
                    }
                        .padding(.top, 3)
                    
                        // Price
                        if let priceTier = PriceTier(rawValue: fragrance.priceTier) {
                            Text("$\(priceTier == .budget ? "100" : priceTier == .midRange ? "140" : "200")")
                                .font(.appTitle)
                                .foregroundColor(.appMaroon)
                                .padding(.top, 7)
                        }
                        
                        // Scent Family Labels (previously Accords)
                        if !fragrance.accords.isEmpty {
                            VStack(alignment: .leading, spacing: 11) {
                                Text("Scents")
                                    .font(.appMartinaPlantijn(size: 18, weight: .semibold))
                                    .foregroundColor(.appMaroon)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(fragrance.accords, id: \.self) { accord in
                                            Text(accord.capitalized)
                                                .font(.appSans(size: 14, weight: .regular))
                                                .foregroundColor(.appMaroon)
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 8)
                                                .background(Color.white)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 30)
                                                        .stroke(Color.appMaroon, lineWidth: 1)
                                                )
                                                .cornerRadius(30)
                                        }
                                    }
                                }
                        }
                            .padding(.top, 12)
                    }
                    
                        // Fragrance Notes with Tabs
                    if !fragrance.topNotes.isEmpty || !fragrance.middleNotes.isEmpty || !fragrance.baseNotes.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                // Tabs
                                HStack(spacing: 32) {
                                    Button(action: { activeNoteCategory = .top }) {
                                        VStack(spacing: 4) {
                                            Text("Top")
                                                .font(.appSubheadline)
                                                .foregroundColor(activeNoteCategory == .top ? .appMaroon : .appSecondaryGray)
                            
                                            if activeNoteCategory == .top {
                                                Rectangle()
                                                    .fill(Color.appMaroon)
                                                    .frame(height: 2)
                            }
                                        }
                                    }
                                    
                                    Button(action: { activeNoteCategory = .middle }) {
                                        VStack(spacing: 4) {
                                            Text("Middle")
                                                .font(.appSubheadline)
                                                .foregroundColor(activeNoteCategory == .middle ? .appMaroon : .appSecondaryGray)
                                            
                                            if activeNoteCategory == .middle {
                                                Rectangle()
                                                    .fill(Color.appMaroon)
                                                    .frame(height: 2)
                    }
                                        }
                                    }
                                    
                                    Button(action: { activeNoteCategory = .base }) {
                                        VStack(spacing: 4) {
                                            Text("Base")
                                                .font(.appSubheadline)
                                                .foregroundColor(activeNoteCategory == .base ? .appMaroon : .appSecondaryGray)
                                            
                                            if activeNoteCategory == .base {
                                                Rectangle()
                                                    .fill(Color.appMaroon)
                                                    .frame(height: 2)
                                            }
                                        }
                                    }
                                    
                                    Spacer()
                                }
                                .padding(.bottom, 8)
                                
                                // Notes
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(currentNotes, id: \.self) { note in
                                            Text(note)
                                                .font(.appSans(size: 14, weight: .regular))
                                        .foregroundColor(.appMaroon)
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 8)
                                                .background(Color.white)
                                                .cornerRadius(30)
                                        }
                                }
                            }
                        }
                            .padding(.top, 24)
                    }
                    
                        Spacer(minLength: 100)
                }
                    .padding(.horizontal, 24)
                    .padding(.top, 29)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                // Floating Purchase Button - pinned to screen
                // For authenticated users: padding accounts for tab bar (70pt)
                // For guest users: reduced padding since no navigation bar (24pt)
                if let purchaseUrl = fragrance.purchaseUrl, let url = URL(string: purchaseUrl) {
                    Link(destination: url) {
                        Text("Purchase")
                            .font(.appSans(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 12)
                            .background(Color.appMaroon)
                            .cornerRadius(30)
                            .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 4)
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, authService.isAuthenticated ? 70 : 24)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            checkIfSaved()
            trackView()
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
                errorMessage = error.localizedDescription
                showError = true
            }
            isLoadingSaved = false
        }
    }
    
    private func trackView() {
        Task {
            try? await fragranceService.trackAction(fragranceId: fragrance.id, action: .viewed)
        }
}

    // MARK: - Computed Properties
    
    private var currentNotes: [String] {
        switch activeNoteCategory {
        case .top:
            return fragrance.topNotes
        case .middle:
            return fragrance.middleNotes
        case .base:
            return fragrance.baseNotes
        }
    }
}



#Preview {
    NavigationView {
        FragranceDetailView(
            fragrance: Fragrance(
                id: UUID(),
                name: "Sample Fragrance",
                brand: "Sample Brand",
                priceTier: 2,
                imageUrl: "https://example.com/image.jpg",
                purchaseUrl: "https://example.com",
                ratingValue: 4.5,
                ratingCount: 100,
                topNotes: ["Bergamot", "Lemon", "Orange"],
                middleNotes: ["Jasmine", "Rose", "Lily"],
                baseNotes: ["Sandalwood", "Musk", "Vanilla"],
                accord1: "citrus",
                accord2: "floral",
                accord3: "woody",
                accord4: "sweet",
                accord5: "fresh",
                description: "A beautiful and elegant fragrance that combines citrus top notes with floral heart and woody base.",
                gender: "unisex",
                createdAt: nil,
                updatedAt: nil
            )
        )
        .environmentObject(SavedFragranceService())
        .environmentObject(FragranceService())
        .environmentObject(AuthService())
    }
}

