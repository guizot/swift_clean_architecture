import Domain
import SwiftUI
import Testing

@testable import DesignSystem

@Suite("AppTheme Resolution & Metrics")
struct AppThemeTests {
    @Test(
        "AppFont maps to the expected SwiftUI Font.Design",
        arguments: [
            (AppFont.system, Font.Design.default),
            (AppFont.rounded, Font.Design.rounded),
            (AppFont.serif, Font.Design.serif),
            (AppFont.monospace, Font.Design.monospaced),
        ]
    )
    func fontDesignMapping(appFont: AppFont, expectedDesign: Font.Design) {
        #expect(AppTheme.fontDesign(for: appFont) == expectedDesign)

        let theme = AppTheme.resolved(isDark: false, accent: .zinc, font: appFont)
        #expect(theme.font == appFont)
        #expect(theme.fontDesign == expectedDesign)
    }

    @Test("AppThemeMode maps to SwiftUI preferredColorScheme")
    func preferredColorSchemeMapping() {
        #expect(AppThemeMode.system.preferredColorScheme == nil)
        #expect(AppThemeMode.light.preferredColorScheme == .light)
        #expect(AppThemeMode.dark.preferredColorScheme == .dark)
    }

    @Test("AppTheme resolves light, dark, and system settings accurately")
    func settingsResolution() {
        let systemSettings = AppSettings(themeMode: .system, accent: .blue, font: .rounded)
        let systemLight = AppTheme.resolved(settings: systemSettings, systemColorScheme: .light)
        let systemDark = AppTheme.resolved(settings: systemSettings, systemColorScheme: .dark)
        #expect(systemLight.isDark == false)
        #expect(systemDark.isDark == true)
        #expect(systemLight.accent == .blue)
        #expect(systemLight.fontDesign == .rounded)

        let forcedLight = AppTheme.resolved(
            settings: AppSettings(themeMode: .light, accent: .green, font: .serif),
            systemColorScheme: .dark
        )
        #expect(forcedLight.isDark == false)
        #expect(forcedLight.colors.hexTokens.background == ZincPalette.zinc50)
        #expect(forcedLight.fontDesign == .serif)

        let forcedDark = AppTheme.resolved(
            settings: AppSettings(themeMode: .dark, accent: .purple, font: .monospace),
            systemColorScheme: .light
        )
        #expect(forcedDark.isDark == true)
        #expect(forcedDark.colors.hexTokens.background == ZincPalette.zinc950)
        #expect(forcedDark.fontDesign == .monospaced)
    }

    @Test("Radii and spacing metrics match exact Zinc Design System tokens")
    func radiiAndSpacingMetrics() {
        let theme = AppTheme.resolved(isDark: false, accent: .zinc, font: .system)

        #expect(AppTheme.cardRadius == 16)
        #expect(AppTheme.searchPillRadius == 24)
        #expect(AppTheme.buttonRadius == 12)
        #expect(AppTheme.swipeActionRadius == 14)
        #expect(AppTheme.toastRadius == 12)
        #expect(AppTheme.listHorizontalPadding == 16)
        #expect(AppTheme.listItemSpacing == 12)
        #expect(AppTheme.cardPadding == 14)
        #expect(AppTheme.settingsCardPadding == 16)

        #expect(theme.cardRadius == 16)
        #expect(theme.searchPillRadius == 24)
        #expect(theme.buttonRadius == 12)
        #expect(theme.swipeActionRadius == 14)
        #expect(theme.toastRadius == 12)
        #expect(theme.listHorizontalPadding == 16)
        #expect(theme.listItemSpacing == 12)
        #expect(theme.cardPadding == 14)
        #expect(theme.settingsCardPadding == 16)
        #expect(theme.metrics.borderWidth == 1)
        #expect(theme.metrics.avatarSize == 56)
        #expect(theme.metrics.accentSwatchSize == 38)
        #expect(theme.metrics.accentSwatchSpacing == 12)
        #expect(theme.metrics.heroExpandedHeight == 250)
        #expect(theme.metrics.heroCollapsedHeight == 56)
    }

    @Test("EnvironmentValues defaults to Light Zinc System theme")
    func environmentDefaultValue() {
        let env = EnvironmentValues()
        #expect(env.appTheme == AppTheme.resolved(isDark: false, accent: .zinc, font: .system))
    }
}
