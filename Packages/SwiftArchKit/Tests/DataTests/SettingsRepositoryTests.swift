import Data
import Domain
import Foundation
import Testing

@Suite("SettingsRepositoryImpl & UserDefaultsSettingsLocalDataSource")
struct SettingsRepositoryTests {
    @Test("returns default settings when storage is empty and persists round-trip changes")
    func settingsPersistenceRoundTrip() throws {
        let suiteName = "com.guizot.swiftarch.tests.settings.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer {
            defaults.removePersistentDomain(forName: suiteName)
        }

        let localDataSource = UserDefaultsSettingsLocalDataSource(userDefaults: defaults)
        let repository = SettingsRepositoryImpl(localDataSource: localDataSource)

        #expect(repository.loadSettings() == AppSettings(themeMode: .system, accent: .zinc, font: .system))

        repository.saveThemeMode(.dark)
        repository.saveAccent(.purple)
        repository.saveFont(.monospace)

        // Verify persisted raw keys directly
        #expect(defaults.string(forKey: UserDefaultsSettingsLocalDataSource.Keys.themeMode) == "dark")
        #expect(defaults.string(forKey: UserDefaultsSettingsLocalDataSource.Keys.accentColor) == "purple")
        #expect(defaults.string(forKey: UserDefaultsSettingsLocalDataSource.Keys.appFont) == "monospace")

        // Verify fresh instance reads back the exact values
        let reloaded = SettingsRepositoryImpl(
            localDataSource: UserDefaultsSettingsLocalDataSource(suiteName: suiteName)
        ).loadSettings()

        #expect(reloaded == AppSettings(themeMode: .dark, accent: .purple, font: .monospace))
    }

    @Test("falls back to defaults when stored values are unknown")
    func invalidStoredValuesFallBackToDefaults() throws {
        let suiteName = "com.guizot.swiftarch.tests.settings.invalid.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer {
            defaults.removePersistentDomain(forName: suiteName)
        }

        defaults.set("invalid_theme", forKey: UserDefaultsSettingsLocalDataSource.Keys.themeMode)
        defaults.set("neon_pink", forKey: UserDefaultsSettingsLocalDataSource.Keys.accentColor)
        defaults.set("comic_sans", forKey: UserDefaultsSettingsLocalDataSource.Keys.appFont)

        let repository = SettingsRepositoryImpl(
            localDataSource: UserDefaultsSettingsLocalDataSource(userDefaults: defaults)
        )

        #expect(repository.loadSettings() == AppSettings(themeMode: .system, accent: .zinc, font: .system))
    }
}
