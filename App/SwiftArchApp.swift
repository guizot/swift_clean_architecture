import Presentation
import SwiftUI

@main
struct SwiftArchApp: App {
    private let container = AppContainer()

    var body: some Scene {
        WindowGroup {
            SwiftArchRootView(
                dependencies: container.presentationDependencies,
                settingsViewModel: container.settingsViewModel
            )
        }
    }
}
