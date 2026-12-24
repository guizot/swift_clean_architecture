public struct SettingsUseCases: Sendable {
    private let repository: any SettingsRepository

    public init(repository: any SettingsRepository) {
        self.repository = repository
    }

    public func load() -> AppSettings {
        repository.loadSettings()
    }

    public func setThemeMode(_ mode: AppThemeMode) {
        repository.saveThemeMode(mode)
    }

    public func setAccent(_ accent: AppAccent) {
        repository.saveAccent(accent)
    }

    public func setFont(_ font: AppFont) {
        repository.saveFont(font)
    }
}
