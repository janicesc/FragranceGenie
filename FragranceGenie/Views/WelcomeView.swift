import SwiftUI

struct WelcomeView: View {
    let onStart: () -> Void
    
    var body: some View {
        ZStack {
            // Background
            Color.appBeige
                .ignoresSafeArea(.all)
            
            GeometryReader { geometry in
                ZStack {
                    // Large abstract shape at bottom - matching prototype
                    // CSS border-radius: 50% 50% 0 0 / 35% 35% 0 0 creates an ellipse with rounded top, flat bottom
                    RoundedEllipseShape()
                        .fill(Color.appDustyBlue)
                        .frame(width: 937, height: 765)
                        .position(
                            x: geometry.size.width / 2,
                            y: geometry.size.height - 200 // Position from bottom
                        )
                    
                    ZStack {
                        // Title and subtitle - moved down by 25%
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Find Your")
                                .font(.appMartinaPlantijn(size: 48, weight: .regular))
                                .foregroundColor(.appMaroon)
                                .lineLimit(1)
                                .padding(.bottom, -5.5) // Reduced by 10% (from -5px to -5.5px)
                            
                            Text("Perfect")
                                .font(.appMartinaPlantijn(size: 48, weight: .regular))
                                .foregroundColor(.appMaroon)
                                .lineLimit(1)
                                .padding(.bottom, -5.5) // Reduced by 10% (from -5px to -5.5px)
                            
                            Text("Scent")
                                .font(.appMartinaPlantijn(size: 48, weight: .regular))
                                .foregroundColor(.appMaroon)
                                .lineLimit(1)
                                .padding(.bottom, 24)
                            
                            Text("Discover fragrances that match your mood, taste, and budget — no more guessing.")
                                .font(.appSans(size: 16, weight: .regular))
                                .foregroundColor(.appMaroon)
                                .lineLimit(nil)
                                .lineSpacing(6)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 32)
                        .position(x: geometry.size.width / 2, y: geometry.size.height * 0.30 + 30) // Changed from 0.25 to 0.35
                        
                        // Start Quiz button at bottom
                        VStack {
                            Spacer()
                            
                            Button(action: onStart) {
                                HStack(spacing: 8) {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 20, weight: .medium))
                                        .foregroundColor(.white)
                                    
                                    Text("Start Quiz")
                                        .font(.appSans(size: 24, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                                .background(Color.appMaroon)
                                .cornerRadius(30)
                                .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 4)
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 64)
                        }
                    }
                }
            }
        }
    }
}


// MARK: - Rounded Ellipse Shape

struct RoundedEllipseShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        // Create an ellipse with rounded top and flat bottom
        // Matching CSS border-radius: 50% 50% 0 0 / 35% 35% 0 0
        let width = rect.width
        let height = rect.height
        let topCurveHeight = height * 0.35 // 35% of height for top curve
        
        // Start from bottom-left
        path.move(to: CGPoint(x: 0, y: height))
        
        // Bottom edge (straight line)
        path.addLine(to: CGPoint(x: width, y: height))
        
        // Right edge (straight line up to where curve starts)
        path.addLine(to: CGPoint(x: width, y: topCurveHeight))
        
        // Top curve - create an elliptical arc using quadratic curve
        // This creates a smooth curve from right to left
        path.addQuadCurve(
            to: CGPoint(x: 0, y: topCurveHeight),
            control: CGPoint(x: width / 2, y: 0)
        )
        
        // Left edge (straight line down)
        path.addLine(to: CGPoint(x: 0, y: height))
        
        path.closeSubpath()
        return path
    }
}

#Preview {
    WelcomeView(onStart: {})
}

