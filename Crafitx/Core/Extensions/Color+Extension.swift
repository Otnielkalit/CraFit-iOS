//
//  Color+Extension.swift
//  Crafitx
//
//  Created by otnielkalit on 13/04/26.
//

import SwiftUI

extension Color {
    // MARK: - Legacy palette (kept for quick rollback)
    static let legacyBackground = Color(red: 25/255, green: 35/255, blue: 51/255)
    static let legacySlogan = Color(red: 90/255, green: 140/255, blue: 145/255)
    static let legacyButton = Color(red: 45/255, green: 58/255, blue: 78/255)
    static let legacyTeal = Color(hex: "6FE7DD")
    static let legacyPurple = Color(hex: "7A6CFF")

    // MARK: - Design tokens (Any + Dark in Assets.xcassets)
    private static func named(_ name: String, fallback: Color) -> Color {
#if canImport(UIKit)
        if let uiColor = UIColor(named: name) {
            return Color(uiColor)
        }
#endif
        return fallback
    }

    static let dsBackground = named("Background", fallback: legacyBackground)
    static let dsSurface = named("Surface", fallback: legacyButton)
    static let dsSurfaceElevated = named("SurfaceElevated", fallback: legacyButton)
    static let dsTextPrimary = named("TextPrimary", fallback: .white)
    static let dsTextSecondary = named("TextSecondary", fallback: .gray)
    static let dsBorder = named("Border", fallback: Color.white.opacity(0.12))
    static let dsAccentTeal = named("AccentTeal", fallback: legacyTeal)
    static let dsAccentViolet = named("AccentViolet", fallback: legacyPurple)

    // MARK: - Backwards-compatible names used across the app
    static let appBackground = dsBackground
    static let appSlogan = dsAccentTeal
    static let appButton = dsSurface
    static let appTeal = dsAccentTeal
    static let appPurple = dsAccentViolet

    static let backgroundColor = appBackground
    static let buttonColor = appButton
    static let saveButtonColor = appSlogan

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r)/255,
            green: Double(g)/255,
            blue: Double(b)/255,
            opacity: Double(a)/255
        )
    }
}
