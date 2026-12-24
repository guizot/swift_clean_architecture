import Domain
import Observation

@Observable
@MainActor
public final class SettingsViewModel {
    public private(set) var settings: AppSettings

    private let useCases: SettingsUseCases

    public init(useCases: SettingsUseCases) {
        self.useCases = useCases
        self.settings = useCases.load()
    }

    public var themeMode: AppThemeMode {
        settings.themeMode
    }

    public var accent: AppAccent {
        settings.accent
    }

    public var font: AppFont {
        settings.font
    }

    public func setThemeMode(_ mode: AppThemeMode) {
        settings.themeMode = mode
        useCases.setThemeMode(mode)
    }

    public func setAccent(_ accent: AppAccent) {
        settings.accent = accent
        useCases.setAccent(accent)
    }

    public func setFont(_ font: AppFont) {
        settings.font = font
        useCases.setFont(font)
    }
}
