import Foundation

@MainActor
extension AXorcist {
    public func handleBatchCommands(command: AXBatchCommand) -> AXResponse {
        self.handleBatchCommands(command: command, traversalOptions: .snapshotDefaults())
    }

    public func handleBatchCommands(
        command: AXBatchCommand,
        traversalOptions: AXTraversalOptions) -> AXResponse
    {
        GlobalAXLogger.shared.log(AXLogEntry(
            level: .info,
            message: "HandleBatch: Received \(command.commands.count) sub-commands."))
        var results: [AnyCodable?] = []
        var errorMessages: [String] = []

        for (index, subCommandEnvelope) in command.commands.enumerated() {
            GlobalAXLogger.shared.log(AXLogEntry(
                level: .debug,
                message: "HandleBatch: Processing sub-command \(index + 1)/\(command.commands.count): " +
                    "ID '\(subCommandEnvelope.commandID)', Type: \(subCommandEnvelope.command.type)"))

            let response = self.processSingleBatchCommand(
                subCommandEnvelope.command,
                traversalOptions: traversalOptions)
            switch response {
            case let .success(payload, _):
                results.append(payload)
            case let .error(errorDetail, _, _):
                let failureMessage = "Sub-command \(subCommandEnvelope.commandID) " +
                    "('\(subCommandEnvelope.command.type)') failed: \(errorDetail)"
                errorMessages.append(failureMessage)
                GlobalAXLogger.shared.log(AXLogEntry(
                    level: .warning,
                    message: "HandleBatch: Sub-command \(subCommandEnvelope.commandID) failed: \(errorDetail)"))
            }
        }

        if errorMessages.isEmpty {
            GlobalAXLogger.shared.log(AXLogEntry(
                level: .info,
                message: "HandleBatch: All \(command.commands.count) sub-commands succeeded."))
            return .successResponse(payload: AnyCodable(BatchResponsePayload(results: results, errors: nil)))
        } else {
            let combinedErrorMessage = "HandleBatch: One or more sub-commands failed. Errors: " +
                errorMessages.joined(separator: "; ")
            GlobalAXLogger.shared.log(AXLogEntry(level: .error, message: combinedErrorMessage))
            return .errorResponse(message: combinedErrorMessage, code: .batchOperationFailed)
        }
    }

    private func processSingleBatchCommand(
        _ command: AXCommand,
        traversalOptions: AXTraversalOptions) -> AXResponse
    {
        if case .batch = command {
            return .errorResponse(
                message: "Nested batch commands are not supported within a single batch operation.",
                code: .invalidCommand)
        }
        if case .observe = command {
            GlobalAXLogger.shared.log(AXLogEntry(level: .info, message: "BatchProc: Processing Observe command."))
        }
        return self.execute(command, traversalOptions: traversalOptions)
    }
}
