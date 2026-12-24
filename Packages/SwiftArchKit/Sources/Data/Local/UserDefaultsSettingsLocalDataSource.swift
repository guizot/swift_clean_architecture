import Domain
import Foundation

public protocol SettingsLocalDataSource: Sendable {
    func loadSettings() -> AppSettings
    func saveThemeMode(_ mode: AppThemeMode)
    func saveAccent(_ accent: AppAccent)
    func saveFont(_ font: AppFont)
}

public final class UserDefaultsSettingsLocalDataSource: SettingsLocalDataSource, @unchecked Sendable {
    public enum Keys {
        public static let themeMode = "theme_mode"
        public static let accentColor = "accent_color"
        public static let appFont = "app_font"
    }

    private let userDefaults: UserDefaults

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public convenience init(suiteName: String?) {
        let defaults = suiteName.flatMap(UserDefaults.init(suiteName:)) ?? .standard
        self.init(userDefaults: defaults)
    }

    public func loadSettings() -> AppSettings {
        let themeMode =
            userDefaults
            .string(forKey: Keys.themeMode)
            .flatMap(AppThemeMode.init(rawValue:)) ?? .system

        let accent =
            userDefaults
            .string(forKey: Keys.accentColor)
            .flatMap(AppAccent.init(rawValue:)) ?? .zinc

        let font =
            userDefaults
            .string(forKey: Keys.appFont)
            .flatMap(AppFont.init(rawValue:)) ?? .system

        return AppSettings(
            themeMode: themeMode,
            accent: accent,
            font: font
        )
    }

    public func saveThemeMode(_ mode: AppThemeMode) {
        userDefaults.set(mode.rawValue, forKey: Keys.themeMode)
    }

    public func saveAccent(_ accent: AppAccent) {
        userDefaults.set(accent.rawValue, forKey: Keys.accentColor)
    }

    public func saveFont(_ font: AppFont) {
        userDefaults.set(font.rawValue, forKey: Keys.appFont)
    }
}
