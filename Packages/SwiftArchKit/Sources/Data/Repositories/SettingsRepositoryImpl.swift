import Domain

public struct SettingsRepositoryImpl: SettingsRepository, Sendable {
    private let localDataSource: any SettingsLocalDataSource

    public init(
        localDataSource: any SettingsLocalDataSource = UserDefaultsSettingsLocalDataSource()
    ) {
        self.localDataSource = localDataSource
    }

    public func loadSettings() -> AppSettings {
        localDataSource.loadSettings()
    }

    public func saveThemeMode(_ mode: AppThemeMode) {
        localDataSource.saveThemeMode(mode)
    }

    public func saveAccent(_ accent: AppAccent) {
        localDataSource.saveAccent(accent)
    }

    public func saveFont(_ font: AppFont) {
        localDataSource.saveFont(font)
    }
}
