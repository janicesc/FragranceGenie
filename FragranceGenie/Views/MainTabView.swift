import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authService: AuthService
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
        TabView(selection: $selectedTab) {
                HomeView(selectedTab: $selectedTab)
                .tag(0)
            
                SavedListView(selectedTab: $selectedTab)
                .tag(1)
                    .opacity(1.0) // Ensure full opacity
            
            SearchView()
                .tag(2)
            
            ProfileView()
                    .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .overlay(
                // Custom bottom navigation bar
                VStack {
                    Spacer()
                    HStack(spacing: 0) {
                        TabButton(
                            icon: "house.fill",
                            title: "Home",
                            isSelected: selectedTab == 0,
                            action: { selectedTab = 0 }
                        )
                        
                        TabButton(
                            icon: "bookmark.fill",
                            title: "Saved",
                            isSelected: selectedTab == 1,
                            action: { selectedTab = 1 }
                        )
                        
                        TabButton(
                            icon: "magnifyingglass",
                            title: "Search",
                            isSelected: selectedTab == 2,
                            action: { selectedTab = 2 }
                        )
                        
                        TabButton(
                            icon: "person.fill",
                            title: "Profile",
                            isSelected: selectedTab == 3,
                            action: { selectedTab = 3 }
                        )
                }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.appMaroon)
        }
                .ignoresSafeArea(edges: .bottom)
            )
        }
    }
}

// MARK: - Tab Button

struct TabButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .white : .appSecondaryGray)
                
                Text(title)
                    .font(.appCaption)
                    .foregroundColor(isSelected ? .white : .appSecondaryGray)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthService())
        .environmentObject(QuizService())
        .environmentObject(SavedFragranceService())
        .environmentObject(FragranceService())
}

