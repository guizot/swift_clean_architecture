import Domain
import SwiftUI

/// Exact hex triple for an accent preset in a given color scheme.
public struct AccentHexTokens: Sendable, Equatable, Hashable {
    public let primary: HexColor
    public let onPrimary: HexColor
    public let primaryContainer: HexColor

    public init(
        primary: HexColor,
        onPrimary: HexColor,
        primaryContainer: HexColor
    ) {
        self.primary = primary
        self.onPrimary = onPrimary
        self.primaryContainer = primaryContainer
    }
}

/// Complete deterministic hex palette resolved for a light/dark mode and accent preset.
public struct AppThemeHexTokens: Sendable, Equatable, Hashable {
    public let background: HexColor
    public let surface: HexColor
    public let surfaceSubtle: HexColor
    public let surfaceElevated: HexColor
    public let border: HexColor
    public let borderStrong: HexColor
    public let textPrimary: HexColor
    public let textSecondary: HexColor
    public let inverseSurface: HexColor
    public let inverseOnSurface: HexColor
    public let error: HexColor
    public let onError: HexColor
    public let errorContainer: HexColor
    public let favoriteActive: HexColor
    public let primary: HexColor
    public let onPrimary: HexColor
    public let primaryContainer: HexColor

    public init(
        background: HexColor,
        surface: HexColor,
        surfaceSubtle: HexColor,
        surfaceElevated: HexColor,
        border: HexColor,
        borderStrong: HexColor,
        textPrimary: HexColor,
        textSecondary: HexColor,
        inverseSurface: HexColor,
        inverseOnSurface: HexColor,
        error: HexColor,
        onError: HexColor,
        errorContainer: HexColor,
        favoriteActive: HexColor,
        primary: HexColor,
        onPrimary: HexColor,
        primaryContainer: HexColor
    ) {
        self.background = background
        self.surface = surface
        self.surfaceSubtle = surfaceSubtle
        self.surfaceElevated = surfaceElevated
        self.border = border
        self.borderStrong = borderStrong
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.inverseSurface = inverseSurface
        self.inverseOnSurface = inverseOnSurface
        self.error = error
        self.onError = onError
        self.errorContainer = errorContainer
        self.favoriteActive = favoriteActive
        self.primary = primary
        self.onPrimary = onPrimary
        self.primaryContainer = primaryContainer
    }
}

/// Zinc neutral palette, semantic surface tokens, and accent presets.
public enum ZincPalette {
    // MARK: - Neutrals

    public static let pureWhite = HexColor(0xFFFFFF)
    public static let zinc50 = HexColor(0xFAFAFA)
    public static let zinc100 = HexColor(0xF4F4F5)
    public static let zinc200 = HexColor(0xE4E4E7)
    public static let zinc300 = HexColor(0xD4D4D8)
    public static let zinc400 = HexColor(0xA1A1AA)
    public static let zinc500 = HexColor(0x71717A)
    public static let zinc600 = HexColor(0x52525B)
    public static let zinc700 = HexColor(0x3F3F46)
    public static let zinc800 = HexColor(0x27272A)
    public static let zinc900 = HexColor(0x18181B)
    public static let zinc950 = HexColor(0x09090B)

    // MARK: - Semantic Error & Favorite Tokens

    public static let red100 = HexColor(0xFEE2E2)
    public static let red400 = HexColor(0xF87171)
    public static let red600 = HexColor(0xDC2626)
    public static let red900 = HexColor(0x7F1D1D)
    public static let red950 = HexColor(0x450A0A)

    public static let rose400 = HexColor(0xFB7185)
    public static let rose600 = HexColor(0xE11D48)

    // MARK: - Hero Header Scrim Tokens

    public static let heroScrimTop = HexColor(0x09090B, alpha: 0.54)
    public static let heroScrimMiddle = HexColor(0x09090B, alpha: 0.08)
    public static let heroScrimBottom = HexColor(0x09090B, alpha: 0.70)

    // MARK: - Accent Presets

    public static func accentTokens(for accent: AppAccent, isDark: Bool) -> AccentHexTokens {
        switch (accent, isDark) {
        case (.zinc, false):
            AccentHexTokens(
                primary: zinc900,
                onPrimary: zinc50,
                primaryContainer: zinc200
            )
        case (.zinc, true):
            AccentHexTokens(
                primary: zinc50,
                onPrimary: zinc900,
                primaryContainer: zinc800
            )
        case (.blue, false):
            AccentHexTokens(
                primary: HexColor(0x2563EB),
                onPrimary: pureWhite,
                primaryContainer: HexColor(0xDBEAFE)
            )
        case (.blue, true):
            AccentHexTokens(
                primary: HexColor(0x60A5FA),
                onPrimary: zinc950,
                primaryContainer: HexColor(0x1E3A8A)
            )
        case (.green, false):
            AccentHexTokens(
                primary: HexColor(0x16A34A),
                onPrimary: pureWhite,
                primaryContainer: HexColor(0xDCFCE7)
            )
        case (.green, true):
            AccentHexTokens(
                primary: HexColor(0x4ADE80),
                onPrimary: zinc950,
                primaryContainer: HexColor(0x14532D)
            )
        case (.purple, false):
            AccentHexTokens(
                primary: HexColor(0x7C3AED),
                onPrimary: pureWhite,
                primaryContainer: HexColor(0xEDE9FE)
            )
        case (.purple, true):
            AccentHexTokens(
                primary: HexColor(0xA78BFA),
                onPrimary: zinc950,
                primaryContainer: HexColor(0x4C1D95)
            )
        case (.amber, false):
            AccentHexTokens(
                primary: HexColor(0xD97706),
                onPrimary: pureWhite,
                primaryContainer: HexColor(0xFEF3C7)
            )
        case (.amber, true):
            AccentHexTokens(
                primary: HexColor(0xFBBF24),
                onPrimary: zinc950,
                primaryContainer: HexColor(0x78350F)
            )
        case (.red, false):
            AccentHexTokens(
                primary: red600,
                onPrimary: pureWhite,
                primaryContainer: red100
            )
        case (.red, true):
            AccentHexTokens(
                primary: red400,
                onPrimary: zinc950,
                primaryContainer: red900
            )
        }
    }

    public static func swatchColor(for accent: AppAccent, isDark: Bool) -> Color {
        accentTokens(for: accent, isDark: isDark).primary.color
    }

    // MARK: - Semantic Resolution

    public static func hexTokens(isDark: Bool, accent: AppAccent) -> AppThemeHexTokens {
        let accentTokens = accentTokens(for: accent, isDark: isDark)

        if isDark {
            return AppThemeHexTokens(
                background: zinc950,
                surface: zinc900,
                surfaceSubtle: zinc800,
                surfaceElevated: zinc700,
                border: zinc800,
                borderStrong: zinc700,
                textPrimary: zinc50,
                textSecondary: zinc400,
                inverseSurface: zinc100,
                inverseOnSurface: zinc900,
                error: red400,
                onError: zinc950,
                errorContainer: red950,
                favoriteActive: rose400,
                primary: accentTokens.primary,
                onPrimary: accentTokens.onPrimary,
                primaryContainer: accentTokens.primaryContainer
            )
        } else {
            return AppThemeHexTokens(
                background: zinc50,
                surface: pureWhite,
                surfaceSubtle: zinc100,
                surfaceElevated: zinc200,
                border: zinc200,
                borderStrong: zinc300,
                textPrimary: zinc950,
                textSecondary: zinc500,
                inverseSurface: zinc900,
                inverseOnSurface: zinc50,
                error: red600,
                onError: pureWhite,
                errorContainer: red100,
                favoriteActive: rose600,
                primary: accentTokens.primary,
                onPrimary: accentTokens.onPrimary,
                primaryContainer: accentTokens.primaryContainer
            )
        }
    }
}
