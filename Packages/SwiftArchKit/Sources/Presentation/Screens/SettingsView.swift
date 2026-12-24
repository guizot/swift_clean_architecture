import DesignSystem
import Domain
import SwiftUI

public struct SettingsView: View {
    @Environment(\.appTheme) private var theme

    private let viewModel: SettingsViewModel

    private static let themeModeOrder: [AppThemeMode] = [.light, .dark, .system]

    public init(viewModel: SettingsViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ZStack {
            theme.colors.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: theme.listItemSpacing) {
                    themeModeSection
                    accentColorSection
                    appFontSection
                }
                .padding(.horizontal, theme.listHorizontalPadding)
                .padding(.vertical, 12)
            }
            .adaptiveScrollEdgeEffect()
        }
        .zincNavigationBar(title: "Settings")
    }

    // MARK: - Sections

    private var themeModeSection: some View {
        ZincCard(padding: theme.settingsCardPadding) {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader(
                    title: "Theme Mode",
                    subtitle: "Choose how Swift Arch matches your appearance."
                )

                ChipFlowLayout(horizontalSpacing: 10, verticalSpacing: 10) {
                    ForEach(Self.themeModeOrder, id: \.self) { mode in
                        filterChip(
                            title: mode.displayName,
                            isSelected: viewModel.themeMode == mode,
                            fontDesign: theme.fontDesign
                        ) {
                            viewModel.setThemeMode(mode)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var accentColorSection: some View {
        ZincCard(padding: theme.settingsCardPadding) {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader(
                    title: "Accent Color",
                    subtitle: "Customize primary buttons, highlights, and active states."
                )

                HStack(spacing: theme.metrics.accentSwatchSpacing) {
                    ForEach(AppAccent.allCases, id: \.self) { accent in
                        accentSwatch(accent)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var appFontSection: some View {
        ZincCard(padding: theme.settingsCardPadding) {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader(
                    title: "App Font",
                    subtitle: "Adjust typography style across the interface."
                )

                ChipFlowLayout(horizontalSpacing: 10, verticalSpacing: 10) {
                    ForEach(AppFont.allCases, id: \.self) { option in
                        filterChip(
                            title: option.displayName,
                            isSelected: viewModel.font == option,
                            fontDesign: AppTheme.fontDesign(for: option)
                        ) {
                            viewModel.setFont(option)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Components

    private func sectionHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(theme.cardTitleFont)
                .foregroundStyle(theme.colors.textPrimary)

            Text(subtitle)
                .font(theme.cardSubtitleFont)
                .foregroundStyle(theme.colors.textSecondary)
        }
    }

    private func filterChip(
        title: String,
        isSelected: Bool,
        fontDesign: Font.Design,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                }
                Text(title)
                    .font(.system(size: 14, weight: isSelected ? .semibold : .medium, design: fontDesign))
            }
            .foregroundStyle(isSelected ? theme.colors.primary : theme.colors.textPrimary)
            .padding(.vertical, 9)
            .padding(.horizontal, 14)
            .background(
                isSelected ? theme.colors.primaryContainer : theme.colors.surfaceSubtle,
                in: Capsule()
            )
            .overlay {
                Capsule()
                    .strokeBorder(
                        isSelected ? theme.colors.primary : theme.colors.border,
                        lineWidth: theme.metrics.borderWidth
                    )
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func accentSwatch(_ accent: AppAccent) -> some View {
        let isSelected = viewModel.accent == accent
        let tokens = ZincPalette.accentTokens(for: accent, isDark: theme.isDark)
        let size = theme.metrics.accentSwatchSize

        return Button {
            viewModel.setAccent(accent)
        } label: {
            ZStack {
                Circle()
                    .fill(tokens.primary.color)
                    .frame(width: size, height: size)

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(tokens.onPrimary.color)
                }
            }
            .overlay {
                Circle()
                    .strokeBorder(
                        isSelected ? theme.colors.textPrimary : theme.colors.borderStrong,
                        lineWidth: isSelected ? 2 : 1
                    )
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accent.displayName)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
