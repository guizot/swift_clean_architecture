public protocol SettingsRepository: Sendable {
    func loadSettings() -> AppSettings
    func saveThemeMode(_ mode: AppThemeMode)
    func saveAccent(_ accent: AppAccent)
    func saveFont(_ font: AppFont)
}
