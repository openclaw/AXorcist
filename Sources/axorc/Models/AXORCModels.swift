import AXorcist
import Foundation

nonisolated let axorcVersion = "0.2.6"

/// Returns a human-readable build stamp (yyMMddHHmm) evaluated at runtime.
/// Good enough for confirming we're on the binary we just built.
var axorcBuildStamp: String {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyMMddHHmm"
    return formatter.string(from: Date())
}

struct BatchQueryResponse: Encodable {
    let commandId: String
    let status: String
    var message: String?
    var data: [AnyCodable?]?
    var errors: [String]?
    var debugLogs: [String]?
}

extension DecodingError {
    var humanReadableDescription: String {
        switch self {
        case let .typeMismatch(type, context):
            let path = context.codingPath.map(\.stringValue).joined(separator: ".")
            return "Type mismatch for \(type): \(context.debugDescription) at \(path)"
        case let .valueNotFound(type, context):
            let path = context.codingPath.map(\.stringValue).joined(separator: ".")
            return "Value not found for \(type): \(context.debugDescription) at \(path)"
        case let .keyNotFound(key, context):
            let path = context.codingPath.map(\.stringValue).joined(separator: ".")
            return "Key not found: \(key.stringValue) at \(path) - \(context.debugDescription)"
        case let .dataCorrupted(context):
            let path = context.codingPath.map(\.stringValue).joined(separator: ".")
            return "Data corrupted: \(context.debugDescription) at \(path)"
        @unknown default: return self.localizedDescription
        }
    }
}
