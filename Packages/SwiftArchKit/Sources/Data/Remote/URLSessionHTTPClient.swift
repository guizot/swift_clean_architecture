import Domain
import Foundation

public final class URLSessionHTTPClient: HTTPClient, Sendable {
    private let session: URLSession

    public init(session: URLSession) {
        self.session = session
    }

    public convenience init(timeoutInterval: TimeInterval = 10) {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = timeoutInterval
        configuration.timeoutIntervalForResource = timeoutInterval
        self.init(session: URLSession(configuration: configuration))
    }

    public func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw GithubError.network("Invalid HTTP response received from server")
        }
        return (data, httpResponse)
    }
}
