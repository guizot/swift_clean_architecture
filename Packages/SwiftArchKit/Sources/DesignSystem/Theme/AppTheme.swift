import Domain
import SwiftUI

/// Resolved SwiftUI colors paired with their exact `AppThemeHexTokens`.
public struct AppThemeColors: Sendable, Equatable {
    public let hexTokens: AppThemeHexTokens

    public init(hexTokens: AppThemeHexTokens) {
        self.hexTokens = hexTokens
    }

    public var background: Color { hexTokens.background.color }
    public var surface: Color { hexTokens.surface.color }
    public var surfaceSubtle: Color { hexTokens.surfaceSubtle.color }
    public var surfaceElevated: Color { hexTokens.surfaceElevated.color }
    public var border: Color { hexTokens.border.color }
    public var borderStrong: Color { hexTokens.borderStrong.color }
    public var textPrimary: Color { hexTokens.textPrimary.color }
    public var textSecondary: Color { hexTokens.textSecondary.color }
    public var inverseSurface: Color { hexTokens.inverseSurface.color }
    public var inverseOnSurface: Color { hexTokens.inverseOnSurface.color }
    public var error: Color { hexTokens.error.color }
    public var onError: Color { hexTokens.onError.color }
    public var errorContainer: Color { hexTokens.errorContainer.color }
    public var favoriteActive: Color { hexTokens.favoriteActive.color }
    public var primary: Color { hexTokens.primary.color }
    public var onPrimary: Color { hexTokens.onPrimary.color }
    public var primaryContainer: Color { hexTokens.primaryContainer.color }
}

/// Spacing, corner radius, and layout tokens matching the Zinc Design System.
public struct AppThemeMetrics: Sendable, Equatable {
    public let cardRadius: CGFloat
    public let searchPillRadius: CGFloat
    public let buttonRadius: CGFloat
    public let swipeActionRadius: CGFloat
    public let toastRadius: CGFloat
    public let listHorizontalPadding: CGFloat
    public let listItemSpacing: CGFloat
    public let cardPadding: CGFloat
    public let settingsCardPadding: CGFloat
    public let borderWidth: CGFloat
    public let avatarSize: CGFloat
    public let accentSwatchSize: CGFloat
    public let accentSwatchSpacing: CGFloat
    public let heroExpandedHeight: CGFloat
    public let heroCollapsedHeight: CGFloat

    public static let standard = AppThemeMetrics(
        cardRadius: 16,
        searchPillRadius: 24,
        buttonRadius: 12,
        swipeActionRadius: 14,
        toastRadius: 12,
        listHorizontalPadding: 16,
        listItemSpacing: 12,
        cardPadding: 14,
        settingsCardPadding: 16,
        borderWidth: 1,
        avatarSize: 56,
        accentSwatchSize: 38,
        accentSwatchSpacing: 12,
        heroExpandedHeight: 250,
        heroCollapsedHeight: 56
    )

    public init(
        cardRadius: CGFloat,
        searchPillRadius: CGFloat,
        buttonRadius: CGFloat,
        swipeActionRadius: CGFloat,
        toastRadius: CGFloat,
        listHorizontalPadding: CGFloat,
        listItemSpacing: CGFloat,
        cardPadding: CGFloat,
        settingsCardPadding: CGFloat,
        borderWidth: CGFloat,
        avatarSize: CGFloat,
        accentSwatchSize: CGFloat,
        accentSwatchSpacing: CGFloat,
        heroExpandedHeight: CGFloat,
        heroCollapsedHeight: CGFloat
    ) {
        self.cardRadius = cardRadius
        self.searchPillRadius = searchPillRadius
        self.buttonRadius = buttonRadius
        self.swipeActionRadius = swipeActionRadius
        self.toastRadius = toastRadius
        self.listHorizontalPadding = listHorizontalPadding
        self.listItemSpacing = listItemSpacing
        self.cardPadding = cardPadding
        self.settingsCardPadding = settingsCardPadding
        self.borderWidth = borderWidth
        self.avatarSize = avatarSize
        self.accentSwatchSize = accentSwatchSize
        self.accentSwatchSpacing = accentSwatchSpacing
        self.heroExpandedHeight = heroExpandedHeight
        self.heroCollapsedHeight = heroCollapsedHeight
    }
}

/// Resolved design-system theme injected into SwiftUI `EnvironmentValues`.
public struct AppTheme: Sendable, Equatable {
    public static let cardRadius: CGFloat = AppThemeMetrics.standard.cardRadius
    public static let searchPillRadius: CGFloat = AppThemeMetrics.standard.searchPillRadius
    public static let buttonRadius: CGFloat = AppThemeMetrics.standard.buttonRadius
    public static let swipeActionRadius: CGFloat = AppThemeMetrics.standard.swipeActionRadius
    public static let toastRadius: CGFloat = AppThemeMetrics.standard.toastRadius
    public static let listHorizontalPadding: CGFloat = AppThemeMetrics.standard.listHorizontalPadding
    public static let listItemSpacing: CGFloat = AppThemeMetrics.standard.listItemSpacing
    public static let cardPadding: CGFloat = AppThemeMetrics.standard.cardPadding
    public static let settingsCardPadding: CGFloat = AppThemeMetrics.standard.settingsCardPadding

    public let isDark: Bool
    public let accent: AppAccent
    public let font: AppFont
    public let colors: AppThemeColors
    public let fontDesign: Font.Design
    public let metrics: AppThemeMetrics

    public init(
        isDark: Bool,
        accent: AppAccent,
        font: AppFont,
        colors: AppThemeColors,
        fontDesign: Font.Design,
        metrics: AppThemeMetrics = .standard
    ) {
        self.isDark = isDark
        self.accent = accent
        self.font = font
        self.colors = colors
        self.fontDesign = fontDesign
        self.metrics = metrics
    }

    public static func resolved(
        isDark: Bool,
        accent: AppAccent,
        font: AppFont
    ) -> AppTheme {
        let hexTokens = ZincPalette.hexTokens(isDark: isDark, accent: accent)
        return AppTheme(
            isDark: isDark,
            accent: accent,
            font: font,
            colors: AppThemeColors(hexTokens: hexTokens),
            fontDesign: fontDesign(for: font),
            metrics: .standard
        )
    }

    public static func resolved(
        settings: AppSettings,
        systemColorScheme: ColorScheme
    ) -> AppTheme {
        let isDark: Bool =
            switch settings.themeMode {
            case .system: systemColorScheme == .dark
            case .light: false
            case .dark: true
            }
        return resolved(isDark: isDark, accent: settings.accent, font: settings.font)
    }

    public static func fontDesign(for font: AppFont) -> Font.Design {
        switch font {
        case .system: .default
        case .rounded: .rounded
        case .serif: .serif
        case .monospace: .monospaced
        }
    }

    // MARK: - Metric Forwarding

    public var cardRadius: CGFloat { metrics.cardRadius }
    public var searchPillRadius: CGFloat { metrics.searchPillRadius }
    public var buttonRadius: CGFloat { metrics.buttonRadius }
    public var swipeActionRadius: CGFloat { metrics.swipeActionRadius }
    public var toastRadius: CGFloat { metrics.toastRadius }
    public var listHorizontalPadding: CGFloat { metrics.listHorizontalPadding }
    public var listItemSpacing: CGFloat { metrics.listItemSpacing }
    public var cardPadding: CGFloat { metrics.cardPadding }
    public var settingsCardPadding: CGFloat { metrics.settingsCardPadding }

    // MARK: - Typography Scale

    public func font(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: fontDesign)
    }

    public var navTitleFont: Font { font(size: 20, weight: .semibold) }
    public var heroExpandedFont: Font { font(size: 26, weight: .semibold) }
    public var heroCollapsedFont: Font { font(size: 20, weight: .semibold) }
    public var detailNameFont: Font { font(size: 24, weight: .bold) }
    public var cardTitleFont: Font { font(size: 16, weight: .bold) }
    public var bodyFont: Font { font(size: 16, weight: .regular) }
    public var subtitleFont: Font { font(size: 14, weight: .regular) }
    public var cardSubtitleFont: Font { font(size: 13, weight: .regular) }
    public var labelFont: Font { font(size: 12, weight: .medium) }
    public var captionFont: Font { font(size: 11, weight: .medium) }
}

extension AppThemeMode {
    public var preferredColorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

extension EnvironmentValues {
    @Entry public var appTheme: AppTheme = AppTheme.resolved(
        isDark: false,
        accent: .zinc,
        font: .system
    )
}

// MARK: - Progressive iOS 26 / macOS 26 Liquid Glass Helpers

private struct AdaptiveGlassPillModifier: ViewModifier {
    @Environment(\.appTheme) private var theme
    let cornerRadius: CGFloat
    let fallbackFill: Color?
    let fallbackBorder: Color?

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if #available(iOS 26.0, macOS 26.0, *) {
            content
                .glassEffect(.regular, in: shape)
                .overlay {
                    shape.strokeBorder(
                        (fallbackBorder ?? theme.colors.border).opacity(0.65),
                        lineWidth: theme.metrics.borderWidth
                    )
                }
        } else {
            content
                .background(fallbackFill ?? theme.colors.surface, in: shape)
                .overlay {
                    shape.strokeBorder(
                        fallbackBorder ?? theme.colors.border,
                        lineWidth: theme.metrics.borderWidth
                    )
                }
        }
    }
}

private struct AdaptiveScrollEdgeEffectModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            content.scrollEdgeEffectStyle(.soft, for: .all)
        } else {
            content
        }
    }
}

extension View {
    /// Applies subtle Liquid Glass styling on iOS 26+ / macOS 26+ while preserving
    /// exact Zinc surface + 1pt border styling on iOS 18-25 / macOS 15-25.
    public func adaptiveGlassPill(
        cornerRadius: CGFloat = AppTheme.searchPillRadius,
        fallbackFill: Color? = nil,
        fallbackBorder: Color? = nil
    ) -> some View {
        modifier(
            AdaptiveGlassPillModifier(
                cornerRadius: cornerRadius,
                fallbackFill: fallbackFill,
                fallbackBorder: fallbackBorder
            )
        )
    }

    /// Applies soft scroll edge effects on iOS 26+ / macOS 26+ and leaves earlier
    /// OS releases untouched.
    public func adaptiveScrollEdgeEffect() -> some View {
        modifier(AdaptiveScrollEdgeEffectModifier())
    }

    /// Injects `AppTheme` and configures the matching SwiftUI font design.
    public func appTheme(_ theme: AppTheme) -> some View {
        self
            .environment(\.appTheme, theme)
            .fontDesign(theme.fontDesign)
    }
}
