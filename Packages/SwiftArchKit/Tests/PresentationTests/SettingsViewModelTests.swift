import Domain
import Presentation
import Testing

@Suite("SettingsViewModel")
@MainActor
struct SettingsViewModelTests {
    @Test("loads initial settings from repository")
    func loadsInitialSettings() {
        let initial = AppSettings(themeMode: .dark, accent: .purple, font: .serif)
        let repo = MockSettingsRepository(initial: initial)
        let vm = SettingsViewModel(useCases: SettingsUseCases(repository: repo))

        #expect(vm.settings == initial)
        #expect(vm.themeMode == .dark)
        #expect(vm.accent == .purple)
        #expect(vm.font == .serif)
    }

    @Test("updates and persists theme mode, accent, and font")
    func persistsUpdates() {
        let repo = MockSettingsRepository()
        let vm = SettingsViewModel(useCases: SettingsUseCases(repository: repo))

        vm.setThemeMode(.light)
        vm.setAccent(.blue)
        vm.setFont(.monospace)

        #expect(vm.themeMode == .light)
        #expect(vm.accent == .blue)
        #expect(vm.font == .monospace)
        #expect(vm.settings == AppSettings(themeMode: .light, accent: .blue, font: .monospace))

        #expect(repo.savedThemes == [.light])
        #expect(repo.savedAccents == [.blue])
        #expect(repo.savedFonts == [.monospace])
        #expect(repo.loadSettings() == AppSettings(themeMode: .light, accent: .blue, font: .monospace))
    }
}
