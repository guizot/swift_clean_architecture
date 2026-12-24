import Domain
import SwiftUI
import Testing

@testable import DesignSystem

@Suite("Zinc Palette & Hex Token Parity")
struct ZincPaletteTests {
    @Test("All 12 Zinc neutral hex tokens match exact specification")
    func neutralHexTokens() {
        #expect(ZincPalette.pureWhite == HexColor(0xFFFFFF))
        #expect(ZincPalette.pureWhite.hexString == "#FFFFFF")

        #expect(ZincPalette.zinc50 == HexColor(0xFAFAFA))
        #expect(ZincPalette.zinc100 == HexColor(0xF4F4F5))
        #expect(ZincPalette.zinc200 == HexColor(0xE4E4E7))
        #expect(ZincPalette.zinc300 == HexColor(0xD4D4D8))
        #expect(ZincPalette.zinc400 == HexColor(0xA1A1AA))
        #expect(ZincPalette.zinc500 == HexColor(0x71717A))
        #expect(ZincPalette.zinc600 == HexColor(0x52525B))
        #expect(ZincPalette.zinc700 == HexColor(0x3F3F46))
        #expect(ZincPalette.zinc800 == HexColor(0x27272A))
        #expect(ZincPalette.zinc900 == HexColor(0x18181B))
        #expect(ZincPalette.zinc950 == HexColor(0x09090B))
        #expect(ZincPalette.zinc950.hexString == "#09090B")
    }

    @Test("HexColor extracts RGB channels and clamps alpha")
    func hexColorChannelExtraction() {
        let color = HexColor(0x2563EB, alpha: 1.5)
        #expect(color.value == 0x2563EB)
        #expect(color.alpha == 1.0)
        #expect(color.red == Double(0x25) / 255.0)
        #expect(color.green == Double(0x63) / 255.0)
        #expect(color.blue == Double(0xEB) / 255.0)
        #expect(color.hexString == "#2563EB")
        #expect(color.description == "#2563EB")

        let clampedLow = HexColor(0x09090B, alpha: -0.5)
        #expect(clampedLow.alpha == 0.0)
    }

    @Test("All Light semantic tokens match exact Zinc specification")
    func lightSemanticTokens() {
        let tokens = ZincPalette.hexTokens(isDark: false, accent: .zinc)

        #expect(tokens.background == HexColor(0xFAFAFA))
        #expect(tokens.surface == HexColor(0xFFFFFF))
        #expect(tokens.surfaceSubtle == HexColor(0xF4F4F5))
        #expect(tokens.surfaceElevated == HexColor(0xE4E4E7))
        #expect(tokens.border == HexColor(0xE4E4E7))
        #expect(tokens.borderStrong == HexColor(0xD4D4D8))
        #expect(tokens.textPrimary == HexColor(0x09090B))
        #expect(tokens.textSecondary == HexColor(0x71717A))
        #expect(tokens.inverseSurface == HexColor(0x18181B))
        #expect(tokens.inverseOnSurface == HexColor(0xFAFAFA))
        #expect(tokens.error == HexColor(0xDC2626))
        #expect(tokens.onError == HexColor(0xFFFFFF))
        #expect(tokens.errorContainer == HexColor(0xFEE2E2))
        #expect(tokens.favoriteActive == HexColor(0xE11D48))
    }

    @Test("All Dark semantic tokens match exact Zinc specification")
    func darkSemanticTokens() {
        let tokens = ZincPalette.hexTokens(isDark: true, accent: .zinc)

        #expect(tokens.background == HexColor(0x09090B))
        #expect(tokens.surface == HexColor(0x18181B))
        #expect(tokens.surfaceSubtle == HexColor(0x27272A))
        #expect(tokens.surfaceElevated == HexColor(0x3F3F46))
        #expect(tokens.border == HexColor(0x27272A))
        #expect(tokens.borderStrong == HexColor(0x3F3F46))
        #expect(tokens.textPrimary == HexColor(0xFAFAFA))
        #expect(tokens.textSecondary == HexColor(0xA1A1AA))
        #expect(tokens.inverseSurface == HexColor(0xF4F4F5))
        #expect(tokens.inverseOnSurface == HexColor(0x18181B))
        #expect(tokens.error == HexColor(0xF87171))
        #expect(tokens.onError == HexColor(0x09090B))
        #expect(tokens.errorContainer == HexColor(0x450A0A))
        #expect(tokens.favoriteActive == HexColor(0xFB7185))
    }

    @Test(
        "All 6 accents match exact Light primary, onPrimary, and primaryContainer hex tokens",
        arguments: [
            (AppAccent.zinc, UInt32(0x18181B), UInt32(0xFAFAFA), UInt32(0xE4E4E7)),
            (AppAccent.blue, UInt32(0x2563EB), UInt32(0xFFFFFF), UInt32(0xDBEAFE)),
            (AppAccent.green, UInt32(0x16A34A), UInt32(0xFFFFFF), UInt32(0xDCFCE7)),
            (AppAccent.purple, UInt32(0x7C3AED), UInt32(0xFFFFFF), UInt32(0xEDE9FE)),
            (AppAccent.amber, UInt32(0xD97706), UInt32(0xFFFFFF), UInt32(0xFEF3C7)),
            (AppAccent.red, UInt32(0xDC2626), UInt32(0xFFFFFF), UInt32(0xFEE2E2)),
        ]
    )
    func lightAccentPresets(
        accent: AppAccent,
        expectedPrimary: UInt32,
        expectedOnPrimary: UInt32,
        expectedContainer: UInt32
    ) {
        let accentTokens = ZincPalette.accentTokens(for: accent, isDark: false)
        #expect(accentTokens.primary == HexColor(expectedPrimary))
        #expect(accentTokens.onPrimary == HexColor(expectedOnPrimary))
        #expect(accentTokens.primaryContainer == HexColor(expectedContainer))

        let resolved = AppTheme.resolved(isDark: false, accent: accent, font: .system)
        #expect(resolved.colors.hexTokens.primary == HexColor(expectedPrimary))
        #expect(resolved.colors.hexTokens.onPrimary == HexColor(expectedOnPrimary))
        #expect(resolved.colors.hexTokens.primaryContainer == HexColor(expectedContainer))
    }

    @Test(
        "All 6 accents match exact Dark primary, onPrimary, and primaryContainer hex tokens",
        arguments: [
            (AppAccent.zinc, UInt32(0xFAFAFA), UInt32(0x18181B), UInt32(0x27272A)),
            (AppAccent.blue, UInt32(0x60A5FA), UInt32(0x09090B), UInt32(0x1E3A8A)),
            (AppAccent.green, UInt32(0x4ADE80), UInt32(0x09090B), UInt32(0x14532D)),
            (AppAccent.purple, UInt32(0xA78BFA), UInt32(0x09090B), UInt32(0x4C1D95)),
            (AppAccent.amber, UInt32(0xFBBF24), UInt32(0x09090B), UInt32(0x78350F)),
            (AppAccent.red, UInt32(0xF87171), UInt32(0x09090B), UInt32(0x7F1D1D)),
        ]
    )
    func darkAccentPresets(
        accent: AppAccent,
        expectedPrimary: UInt32,
        expectedOnPrimary: UInt32,
        expectedContainer: UInt32
    ) {
        let accentTokens = ZincPalette.accentTokens(for: accent, isDark: true)
        #expect(accentTokens.primary == HexColor(expectedPrimary))
        #expect(accentTokens.onPrimary == HexColor(expectedOnPrimary))
        #expect(accentTokens.primaryContainer == HexColor(expectedContainer))

        let resolved = AppTheme.resolved(isDark: true, accent: accent, font: .system)
        #expect(resolved.colors.hexTokens.primary == HexColor(expectedPrimary))
        #expect(resolved.colors.hexTokens.onPrimary == HexColor(expectedOnPrimary))
        #expect(resolved.colors.hexTokens.primaryContainer == HexColor(expectedContainer))
    }

    @Test("All AppAccent cases are covered")
    func accentCaseCoverage() {
        #expect(AppAccent.allCases.count == 6)
        for accent in AppAccent.allCases {
            let light = ZincPalette.accentTokens(for: accent, isDark: false)
            let dark = ZincPalette.accentTokens(for: accent, isDark: true)
            #expect(light != dark)
        }
    }
}
