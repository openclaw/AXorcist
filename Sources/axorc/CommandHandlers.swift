import AXorcist
import Foundation

@MainActor
func handleBatchCommand(
    command: CommandEnvelope,
    axorcist: AXorcist,
    debugCLI: Bool,
    traversalOptions: AXTraversalOptions) -> String
{
    guard let batchCmd = command.command.toAXCommand(commandEnvelope: command) else {
        return encodeBatchConversionFailure(commandId: command.commandId)
    }

    let axResponse = axorcist.runCommand(
        AXCommandEnvelope(commandID: command.commandId, command: batchCmd),
        traversalOptions: traversalOptions)
    var finalResponseObject = buildBatchResponse(commandId: command.commandId, axResponse: axResponse)

    if debugCLI || command.debugLogging {
        finalResponseObject.debugLogs = GlobalAXLogger.shared.getLogsAsStrings()
    }

    return encodeBatchQueryResponse(finalResponseObject)
}

@MainActor
func handlePingCommand(command: CommandEnvelope, inputSource: String, debugCLI: Bool) -> String {
    axDebugLog("Ping command received. Responding with structured response.")
    let message = command.payload?["message"] ?? ""
    let source = if inputSource.hasPrefix("File: ") {
        inputSource
    } else if inputSource == "Direct argument" {
        "Direct Argument Payload"
    } else {
        "Input source: \(inputSource)"
    }
    let response = SimpleSuccessResponse(
        commandId: command.commandId,
        status: "success",
        message: "Ping handled by AXORCCommand. \(source)",
        details: message.isEmpty ? nil : message,
        debugLogs: debugCLI || command.debugLogging ? GlobalAXLogger.shared.getLogsAsStrings() : nil)
    return encodeToJson(response) ?? encodeErrorFallback(message: "Failed to encode ping response")
}

@MainActor
private func encodeBatchConversionFailure(commandId: String) -> String {
    let response = BatchQueryResponse(
        commandId: commandId,
        status: "error",
        message: "Failed to create AXCommand for Batch")
    return encodeBatchQueryResponse(response)
}

private func buildBatchResponse(commandId: String, axResponse: AXResponse) -> BatchQueryResponse {
    if case let .error(message, _, _) = axResponse {
        return BatchQueryResponse(commandId: commandId, status: "error", message: message)
    }
    guard let payload = axResponse.payload?.value as? BatchResponsePayload else {
        return BatchQueryResponse(
            commandId: commandId,
            status: "error",
            message: "Batch success but payload was not BatchResponsePayload",
            debugLogs: nil)
    }

    return BatchQueryResponse(
        commandId: commandId,
        status: "success",
        data: payload.results,
        errors: payload.errors,
        debugLogs: nil)
}

private func encodeBatchQueryResponse(_ response: BatchQueryResponse) -> String {
    encodeToJson(response) ??
        encodeErrorFallback(commandId: response.commandId, message: "Encoding batch response failed")
}
