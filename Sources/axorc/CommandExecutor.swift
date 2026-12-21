import ApplicationServices
import AXorcist
import Foundation

@MainActor
enum CommandExecutor {
    static func execute(
        command: CommandEnvelope,
        inputSource: String = "STDIN",
        axorcist: AXorcist,
        debugCLI: Bool,
        traversalOptions: AXTraversalOptions = .standard) -> String
    {
        let previousDetailLevel = self.setupDetailLevelForCommand(
            commandDebugLogging: command.debugLogging,
            cliDebug: debugCLI)

        defer {
            if let prevLevel = previousDetailLevel {
                GlobalAXLogger.shared.detailLevel = prevLevel
            }
        }

        axDebugLog(
            "Executing command: \(command.command) (ID: \(command.commandId)), "
                + "cmdDebug: \(command.debugLogging), cliDebug: \(debugCLI)")

        let response: HandlerResponse
        switch command.command {
        case .ping:
            return handlePingCommand(command: command, inputSource: inputSource, debugCLI: debugCLI)
        case .batch:
            return handleBatchCommand(
                command: command, axorcist: axorcist, debugCLI: debugCLI, traversalOptions: traversalOptions)
        case .stopObservation:
            return self.handleStopObservationCommand(command: command, axorcist: axorcist, debugCLI: debugCLI)
        case .isProcessTrusted:
            return self.handleIsProcessTrustedCommand(command: command)
        case .isAXFeatureEnabled:
            return self.handleIsAXFeatureEnabledCommand(command: command)
        case .setNotificationHandler, .removeNotificationHandler, .getElementDescription:
            response = .failure(errorMessage: "\(command.command.rawValue) is not implemented in axorc")
        case .performAction where command.actionName == nil:
            response = .failure(errorMessage: "performAction requires actionName")
        case .query, .getAttributes, .describeElement, .extractText, .getElementAtPoint, .getFocusedElement,
             .setFocusedValue, .observe, .performAction, .collectAll:
            response = self.executeLibraryCommand(
                command, axorcist: axorcist, debugCLI: debugCLI, traversalOptions: traversalOptions)
        }
        return finalizeAndEncodeResponse(
            commandId: command.commandId,
            commandType: command.command.rawValue,
            handlerResponse: response,
            debugCLI: debugCLI,
            commandDebugLogging: command.debugLogging)
    }

    static func stopObservations(axorcist: AXorcist) {
        axorcist.stopObserving()
    }

    // MARK: Private

    private static func setupDetailLevelForCommand(commandDebugLogging: Bool, cliDebug: Bool) -> AXLogDetailLevel? {
        // CLI --debug owns global logging; a command can request more detail within it.
        guard cliDebug, commandDebugLogging, GlobalAXLogger.shared.detailLevel != .verbose else { return nil }
        let previousDetailLevel = GlobalAXLogger.shared.detailLevel
        GlobalAXLogger.shared.detailLevel = .verbose
        axDebugLog("[CommandExecutor.setupDetailLevel] Upped detail level to verbose for this command.")
        return previousDetailLevel
    }

    private static func executeLibraryCommand(
        _ command: CommandEnvelope,
        axorcist: AXorcist,
        debugCLI: Bool,
        traversalOptions: AXTraversalOptions) -> HandlerResponse
    {
        if command.command == .collectAll {
            axDebugLog("CollectAll called. debugCLI=\(debugCLI). Passing to axorcist.handleCollectAll.")
        }
        guard let axCommand = command.command.toAXCommand(commandEnvelope: command) else {
            let name = command.command.rawValue.prefix(1).uppercased() + command.command.rawValue.dropFirst()
            axErrorLog("Failed to convert \(name) to AXCommand")
            return .failure(errorMessage: "Internal error: Failed to create AXCommand for \(name)")
        }
        let response = axorcist.runCommand(
            AXCommandEnvelope(commandID: command.commandId, command: axCommand),
            traversalOptions: traversalOptions)
        // The collectAll wire response historically omits the library error code.
        if command.command == .collectAll, case let .error(message, _, _) = response {
            return .failure(errorMessage: message)
        }
        return HandlerResponse(from: response)
    }

    private static func handleStopObservationCommand(
        command: CommandEnvelope,
        axorcist: AXorcist,
        debugCLI: Bool) -> String
    {
        self.stopObservations(axorcist: axorcist)
        let stopResponse = FinalResponse(
            commandId: command.commandId,
            commandType: command.command.rawValue,
            status: "success",
            data: AnyCodable("All observations stopped"),
            error: nil,
            errorCode: nil,
            debugLogs: debugCLI || command.debugLogging ? GlobalAXLogger.shared.getLogsAsStrings() : nil)
        return encodeToJson(stopResponse) ??
            encodeErrorFallback(commandId: command.commandId, message: "Encoding stopObservation response failed")
    }

    @MainActor
    private static func handleIsProcessTrustedCommand(command: CommandEnvelope) -> String {
        let trustedResponse = ProcessTrustedResponse(
            commandId: command.commandId,
            status: "success",
            trusted: AXIsProcessTrusted())
        return encodeToJson(trustedResponse) ??
            encodeErrorFallback(commandId: command.commandId, message: "Encoding isProcessTrusted response failed")
    }

    @MainActor
    private static func handleIsAXFeatureEnabledCommand(command: CommandEnvelope) -> String {
        let axEnabled = AXIsProcessTrustedWithOptions(nil)
        let featureEnabledResponse = AXFeatureEnabledResponse(
            commandId: command.commandId,
            status: "success",
            enabled: axEnabled)
        return encodeToJson(featureEnabledResponse) ??
            encodeErrorFallback(commandId: command.commandId, message: "Encoding isAXFeatureEnabled response failed")
    }
}
