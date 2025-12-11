import SwiftUI

extension Font {
    /// Serif font: Martina Plantijn for headings/titles, fallback to system serif
    static func appSerif(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        // Use Martina Plantijn for headings and titles (typically larger sizes)
        if size >= 20 {
            return appMartinaPlantijn(size: size, weight: weight)
        } else {
            // For smaller serif text, try Libre Baskerville first, then fallback
        if let customFont = UIFont(name: "Libre Baskerville", size: size) {
            return Font(customFont).weight(weight)
        } else {
            // Fallback to system serif
            return .system(size: size, weight: weight, design: .serif)
            }
        }
    }
    
    /// Sans-serif font: "Geist", "Geist Fallback"
    static func appSans(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        if let customFont = UIFont(name: "Geist", size: size) {
            return Font(customFont).weight(weight)
        } else if let fallbackFont = UIFont(name: "Geist Fallback", size: size) {
            return Font(fallbackFont).weight(weight)
        } else {
            // Fallback to system sans-serif
            return .system(size: size, weight: weight, design: .default)
        }
    }
    
    /// Mono font: "Geist Mono", "Geist Mono Fallback"
    static func appMono(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        if let customFont = UIFont(name: "Geist Mono", size: size) {
            return Font(customFont).weight(weight)
        } else if let fallbackFont = UIFont(name: "Geist Mono Fallback", size: size) {
            return Font(fallbackFont).weight(weight)
        } else {
            // Fallback to system monospaced
            return .system(size: size, weight: weight, design: .monospaced)
        }
    }
    
    /// Custom font family: "Martina Plantijn Test", Georgia, sans-serif
    static func appFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        // Try custom font first, fallback to system font with Georgia-like characteristics
        if let customFont = UIFont(name: "Martina Plantijn Test", size: size) {
            return Font(customFont).weight(weight)
        } else {
            // Fallback to system font with serif design (similar to Georgia)
            return .system(size: size, weight: weight, design: .serif)
        }
    }
    
    /// Martina Plantijn font family for headings, titles, and subtitles
    static func appMartinaPlantijn(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        // Map Font.Weight to specific font file names
        // Note: Font names must match the PostScript name in the font file, not just the filename
        let fontName: String
        switch weight {
        case .light, .ultraLight, .thin:
            fontName = "TestMartinaPlantijn-Light"
        case .medium, .semibold, .bold, .heavy, .black:
            fontName = "TestMartinaPlantijn-Medium"
        default: // .regular
            fontName = "TestMartinaPlantijn-Regular"
        }
        
        // Try the exact name first
        if let customFont = UIFont(name: fontName, size: size) {
            return Font(customFont)
        }
        
        // Try alternative naming variations (PostScript names can vary)
        let alternatives: [String]
        switch weight {
        case .light, .ultraLight, .thin:
            alternatives = [
                "MartinaPlantijn-Light",
                "Test Martina Plantijn Light",
                "TestMartinaPlantijnLight",
                "MartinaPlantijnTest-Light"
            ]
        case .medium, .semibold, .bold, .heavy, .black:
            alternatives = [
                "MartinaPlantijn-Medium",
                "Test Martina Plantijn Medium",
                "TestMartinaPlantijnMedium",
                "MartinaPlantijnTest-Medium"
            ]
        default:
            alternatives = [
                "MartinaPlantijn-Regular",
                "Test Martina Plantijn Regular",
                "TestMartinaPlantijnRegular",
                "MartinaPlantijnTest-Regular"
            ]
        }
        
        for altName in alternatives {
            if let customFont = UIFont(name: altName, size: size) {
                print("✅ Found font with alternative name: \(altName)")
                return Font(customFont)
            }
        }
        
        // Debug: Print available fonts to help identify the correct name
        #if DEBUG
        _ = Self.printAvailableMartinaFonts(attemptedName: fontName)
        #endif
        
        // Fallback to system serif
        return .system(size: size, weight: weight, design: .serif)
    }
    
    #if DEBUG
    private static var hasPrintedFonts = false
    
    private static func printAvailableMartinaFonts(attemptedName: String) -> Bool {
        guard !hasPrintedFonts else { return false }
        hasPrintedFonts = true
        
        print("🔍 Searching for Martina Plantijn fonts...")
        print("📋 Trying to load: \(attemptedName)")
        
        // Get all font families and search for matching fonts
        let allFamilies = UIFont.familyNames.sorted()
        var foundFonts: [String] = []
        
        for family in allFamilies {
            let fonts = UIFont.fontNames(forFamilyName: family)
            for font in fonts {
                if font.localizedCaseInsensitiveContains("Martina") || 
                   font.localizedCaseInsensitiveContains("Plantijn") {
                    foundFonts.append(font)
                    print("  ✅ Found: \(font) (Family: \(family))")
                }
            }
        }
        
        if foundFonts.isEmpty {
            print("⚠️ No Martina Plantijn fonts found in system.")
            print("   Make sure:")
            print("   1. Font files (.otf) are added to Xcode project")
            print("   2. Font files are included in the app target (check Target Membership)")
            print("   3. Font files are in the app bundle")
            print("   4. If using Info.plist, add 'UIAppFonts' key with font filenames")
            print("   📁 Font files should be: TestMartinaPlantijn-Light.otf, TestMartinaPlantijn-Regular.otf, TestMartinaPlantijn-Medium.otf")
        } else {
            print("✅ Found \(foundFonts.count) matching font(s). Use these exact names in code:")
            for font in foundFonts {
                print("   - \"\(font)\"")
            }
        }
        
        return !foundFonts.isEmpty
    }
    #endif
    
    /// Large title with Martina Plantijn font
    static var appLargeTitle: Font {
        appMartinaPlantijn(size: 34, weight: .medium)
    }
    
    /// Title with Martina Plantijn font
    static var appTitle: Font {
        appMartinaPlantijn(size: 28, weight: .medium)
    }
    
    /// Title 2 with Martina Plantijn font
    static var appTitle2: Font {
        appMartinaPlantijn(size: 22, weight: .medium)
    }
    
    /// Title 3 with Martina Plantijn font
    static var appTitle3: Font {
        appMartinaPlantijn(size: 20, weight: .medium)
    }
    
    /// Headline with Martina Plantijn font
    static var appHeadline: Font {
        appMartinaPlantijn(size: 17, weight: .medium)
    }
    
    /// Body with custom font (keeping original for body text)
    static var appBody: Font {
        appFont(size: 17, weight: .regular)
    }
    
    /// Subheadline with Martina Plantijn font
    static var appSubheadline: Font {
        appMartinaPlantijn(size: 15, weight: .regular)
    }
    
    /// Caption with custom font (keeping original for captions)
    static var appCaption: Font {
        appFont(size: 12, weight: .regular)
    }
}

