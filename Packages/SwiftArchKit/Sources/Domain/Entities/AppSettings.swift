public enum AppThemeMode: String, Sendable, Equatable, Hashable, CaseIterable, Codable {
    case system
    case light
    case dark

    public var displayName: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }
}

public enum AppAccent: String, Sendable, Equatable, Hashable, CaseIterable, Codable {
    case zinc
    case blue
    case green
    case purple
    case amber
    case red

    public var displayName: String {
        switch self {
        case .zinc: "Zinc"
        case .blue: "Blue"
        case .green: "Green"
        case .purple: "Purple"
        case .amber: "Amber"
        case .red: "Red"
        }
    }
}

public enum AppFont: String, Sendable, Equatable, Hashable, CaseIterable, Codable {
    case system
    case rounded
    case serif
    case monospace

    public var displayName: String {
        switch self {
        case .system: "Default"
        case .rounded: "Rounded"
        case .serif: "Serif"
        case .monospace: "Monospace"
        }
    }
}

public struct AppSettings: Sendable, Equatable, Hashable, Codable {
    public var themeMode: AppThemeMode
    public var accent: AppAccent
    public var font: AppFont

    public init(
        themeMode: AppThemeMode = .system,
        accent: AppAccent = .zinc,
        font: AppFont = .system
    ) {
        self.themeMode = themeMode
        self.accent = accent
        self.font = font
    }
}
