import SwiftUI

// MARK: - Filter Button (Shared Component)

struct FilterButton: View {
    let title: String
    
    var body: some View {
        Button(action: {}) {
            HStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .regular, design: .default))
                    .foregroundColor(.appMaroon)
                
                Image(systemName: "chevron.down")
                    .font(.system(size: 12))
                    .foregroundColor(.appMaroon)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.white)
            .cornerRadius(30)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Filter Dropdown Button (Shared Component)

enum FilterType: Hashable {
    case scent, note, brand, price, gender, rating
}

struct FilterButtonFrameKey: PreferenceKey {
    static var defaultValue: [FilterType: CGRect] = [:]
    
    static func reduce(value: inout [FilterType: CGRect], nextValue: () -> [FilterType: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

struct FilterDropdownButton: View {
    let title: String
    let filterType: FilterType
    let isOpen: Bool
    let isActive: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 14, weight: .regular))
                Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color.white)
            )
            .overlay(
                Capsule()
                    .inset(by: 0.5)
                    .stroke(
                        isActive ? Color.appMaroon : Color.clear,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.vertical, 2)
        .background(
            GeometryReader { geo in
                Color.clear
                    .preference(
                        key: FilterButtonFrameKey.self,
                        value: [filterType: geo.frame(in: .named("SearchViewSpace"))]
                    )
            }
        )
    }
}
