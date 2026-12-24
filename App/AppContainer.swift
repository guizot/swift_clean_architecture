import Data
import Domain
import Foundation
import Presentation
import SwiftData

@MainActor
protocol AppDependencyContainer: AnyObject {
    var baseURL: URL { get }
    var tokenProvider: any TokenProvider { get }
    var httpClient: any HTTPClient { get }
    var remoteDataSource: any GithubRemoteDataSource { get }
    var localDataSource: any GithubLocalDataSource { get }
    var githubRepository: any GithubRepository { get }
    var settingsRepository: any SettingsRepository { get }
    var presentationDependencies: PresentationDependencies { get }
    var settingsViewModel: SettingsViewModel { get }
}

@MainActor
final class AppContainer: AppDependencyContainer {
    private static let baseURLKey = "GITHUB_API_BASE_URL"
    private static let defaultTimeoutInterval: TimeInterval = 10

    let baseURL: URL
    let tokenProvider: any TokenProvider
    let httpClient: any HTTPClient
    let remoteDataSource: any GithubRemoteDataSource
    let localDataSource: any GithubLocalDataSource
    let githubRepository: any GithubRepository
    let settingsRepository: any SettingsRepository
    let presentationDependencies: PresentationDependencies
    let settingsViewModel: SettingsViewModel

    init(
        environment: [String: String] = ProcessInfo.processInfo.environment,
        bundle: Bundle = .main,
        userDefaults: UserDefaults = .standard
    ) {
        let resolvedBaseURL = Self.resolveBaseURL(environment: environment, bundle: bundle)
        let tokenProvider = CompositeTokenProvider.standard(bundle: bundle)
        let httpClient = URLSessionHTTPClient(timeoutInterval: Self.defaultTimeoutInterval)
        let requestBuilder = GithubRequestBuilder(
            baseURL: resolvedBaseURL,
            tokenProvider: tokenProvider,
            timeoutInterval: Self.defaultTimeoutInterval
        )
        let remoteDataSource = DefaultGithubRemoteDataSource(
            httpClient: httpClient,
            requestBuilder: requestBuilder
        )

        let modelContainer = Self.makeModelContainer()
        let localDataSource = SwiftDataGithubLocalDataSource(modelContainer: modelContainer)

        let githubRepository = GithubRepositoryImpl(
            remoteDataSource: remoteDataSource,
            localDataSource: localDataSource
        )
        let settingsRepository = SettingsRepositoryImpl(
            localDataSource: UserDefaultsSettingsLocalDataSource(userDefaults: userDefaults)
        )

        let presentationDependencies = PresentationDependencies(
            githubRepository: githubRepository,
            settingsRepository: settingsRepository
        )
        let settingsViewModel = SettingsViewModel(useCases: presentationDependencies.settings)

        self.baseURL = resolvedBaseURL
        self.tokenProvider = tokenProvider
        self.httpClient = httpClient
        self.remoteDataSource = remoteDataSource
        self.localDataSource = localDataSource
        self.githubRepository = githubRepository
        self.settingsRepository = settingsRepository
        self.presentationDependencies = presentationDependencies
        self.settingsViewModel = settingsViewModel
    }

    private static func resolveBaseURL(
        environment: [String: String],
        bundle: Bundle
    ) -> URL {
        let candidates: [String?] = [
            environment[baseURLKey],
            bundle.object(forInfoDictionaryKey: baseURLKey) as? String,
        ]

        for raw in candidates {
            if let url = parseValidBaseURL(raw) {
                return url
            }
        }

        return GithubRequestBuilder.defaultBaseURL
    }

    private static func parseValidBaseURL(_ raw: String?) -> URL? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
            !trimmed.isEmpty
        else {
            return nil
        }

        if trimmed.hasPrefix("$(") && trimmed.hasSuffix(")") {
            return nil
        }

        guard let components = URLComponents(string: trimmed),
            let scheme = components.scheme?.lowercased(),
            scheme == "https" || scheme == "http",
            let host = components.host,
            !host.isEmpty,
            let url = components.url
        else {
            return nil
        }

        return url
    }

    private static func makeModelContainer() -> ModelContainer {
        do {
            return try SwiftDataGithubLocalDataSource.makeContainer(inMemory: false)
        } catch {
            do {
                return try SwiftDataGithubLocalDataSource.makeContainer(inMemory: true)
            } catch {
                preconditionFailure("Unable to initialize SwiftData ModelContainer: \(error)")
            }
        }
    }
}
