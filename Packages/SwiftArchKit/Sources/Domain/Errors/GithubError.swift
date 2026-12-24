import Foundation

public enum GithubError: Error, Sendable, Equatable, LocalizedError {
    case missingUsername
    case httpStatus(Int, context: String)
    case network(String)
    case decoding(String)
    case storage(String)

    public var errorDescription: String? {
        switch self {
        case .missingUsername:
            "Username is missing"
        case .httpStatus(let code, let context):
            "\(context) (HTTP \(code))"
        case .network(let message):
            message
        case .decoding(let message):
            message
        case .storage(let message):
            message
        }
    }
}
