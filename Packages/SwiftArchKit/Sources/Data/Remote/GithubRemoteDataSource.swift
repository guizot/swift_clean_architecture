import Domain
import Foundation

public protocol GithubRemoteDataSource: Sendable {
    func searchUsers(
        query: String,
        page: Int,
        pageSize: Int
    ) async throws(GithubError) -> GithubSearchResponseDTO

    func getUserDetail(username: String) async throws(GithubError) -> GithubUserDetailDTO
}

public struct DefaultGithubRemoteDataSource: GithubRemoteDataSource, Sendable {
    private let httpClient: any HTTPClient
    private let requestBuilder: GithubRequestBuilder

    public init(
        httpClient: any HTTPClient = URLSessionHTTPClient(),
        requestBuilder: GithubRequestBuilder = GithubRequestBuilder()
    ) {
        self.httpClient = httpClient
        self.requestBuilder = requestBuilder
    }

    public func searchUsers(
        query: String,
        page: Int,
        pageSize: Int
    ) async throws(GithubError) -> GithubSearchResponseDTO {
        let request = try requestBuilder.searchUsersRequest(
            query: query,
            page: page,
            pageSize: pageSize
        )
        return try await perform(request, httpErrorContext: "GitHub search failed")
    }

    public func getUserDetail(username: String) async throws(GithubError) -> GithubUserDetailDTO {
        let trimmed = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let request = try requestBuilder.userDetailRequest(username: trimmed)
        return try await perform(request, httpErrorContext: "Failed to load user '\(trimmed)'")
    }

    private func perform<T: Decodable>(
        _ request: URLRequest,
        httpErrorContext: String
    ) async throws(GithubError) -> T {
        let data: Data
        let response: HTTPURLResponse

        do {
            (data, response) = try await httpClient.data(for: request)
        } catch let error as GithubError {
            throw error
        } catch {
            throw .network(error.localizedDescription)
        }

        guard (200..<300).contains(response.statusCode) else {
            throw .httpStatus(response.statusCode, context: httpErrorContext)
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            throw .decoding("Failed to decode GitHub response: \(error.localizedDescription)")
        }
    }
}
