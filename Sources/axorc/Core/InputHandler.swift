// InputHandler.swift - Handles input parsing for AXORC CLI

import AXorcist // For ax...Log helpers
import Foundation

enum InputHandler {
    // MARK: Internal

    struct ParseResult {
        let jsonString: String?
        let sourceDescription: String
        let error: String?
    }

    typealias Result = ParseResult

    static func decodeCommands(from data: Data) throws -> [CommandEnvelope] {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let commands = try decoder.decode(CommandInput.self, from: data).commands
        for command in commands {
            try self.validateSelectors(in: command, path: "")
        }
        return commands
    }

    /// Swift callers can explicitly match empty attributes. CLI selectors may come from unset variables.
    private static func validateSelectors(in command: CommandEnvelope, path: String) throws {
        func check(_ value: String, _ field: String) throws {
            guard !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw DecodingError.dataCorrupted(.init(
                    codingPath: [(path + field).codingKey], debugDescription: "Selector must not be blank."))
            }
        }

        if let locator = command.locator, locator.criteria.isEmpty, locator.rootElementPathHint?.isEmpty ?? true {
            throw DecodingError.dataCorrupted(.init(
                codingPath: [(path + "locator").codingKey],
                debugDescription: "A locator requires criteria or a path_from_root."))
        }
        for (field, empty) in [
            ("path_hint", command.pathHint?.isEmpty),
            ("attributes", command.attributes?.isEmpty),
            ("locator.path_from_root", command.locator?.rootElementPathHint?.isEmpty),
        ] where empty == true {
            throw DecodingError.dataCorrupted(.init(
                codingPath: [(path + field).codingKey], debugDescription: "Selector must not be empty."))
        }
        for (index, hint) in (command.pathHint ?? []).enumerated() {
            try check(hint, "path_hint[\(index)]")
        }
        for (index, criterion) in (command.locator?.criteria ?? []).enumerated() {
            try check(criterion.value, "locator.criteria[\(index)].value")
        }
        for (index, step) in (command.locator?.rootElementPathHint ?? []).enumerated() {
            try check(step.value, "locator.path_from_root[\(index)].value")
        }
        for (field, filters) in [
            ("filter_criteria", command.filterCriteria),
            ("locator.descendant_criteria", command.locator?.descendantCriteria),
        ] {
            guard let filters else { continue }
            guard !filters.isEmpty else {
                throw DecodingError.dataCorrupted(.init(
                    codingPath: [(path + field).codingKey], debugDescription: "Filters must not be empty."))
            }
            for (key, value) in filters {
                try check(key, field)
                try check(value, field)
            }
        }
        for (index, child) in (command.subCommands ?? []).enumerated() {
            try self.validateSelectors(in: child, path: "\(path)sub_commands[\(index)].")
        }
    }

    static func parseInput(
        stdin: Bool,
        file: String?,
        json: String?,
        directPayload: String?) -> ParseResult
    {
        axDebugLog("InputHandler: Parsing input...")

        let activeInputFlags = (stdin ? 1 : 0) + (file != nil ? 1 : 0) + (json != nil ? 1 : 0)
        let positionalPayloadProvided = directPayload != nil &&
            !(directPayload?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)

        if activeInputFlags > 1 {
            return self.handleMultipleInputFlags()
        } else if stdin {
            return self.handleStdinInput()
        } else if let filePath = file {
            return self.handleFileInput(filePath: filePath)
        } else if let jsonString = json {
            axDebugLog("Using --json flag with payload of \(jsonString.count) characters.")
            let trimmedJsonString = jsonString.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmedJsonString.isEmpty {
                let error = "Error: --json argument was provided but the string is empty or only whitespace."
                axErrorLog(error)
                return ParseResult(jsonString: nil, sourceDescription: "--json argument", error: error)
            }
            return ParseResult(jsonString: trimmedJsonString, sourceDescription: "--json argument", error: nil)
        } else if positionalPayloadProvided {
            return self.handleDirectPayload(directPayload: directPayload)
        } else {
            return self.handleNoInput()
        }
    }

    // MARK: Private

    private struct CommandInput: Decodable {
        let commands: [CommandEnvelope]

        init(from decoder: any Decoder) throws {
            // Probe only the container shape; a malformed array entry must keep its own decoding error.
            if (try? decoder.unkeyedContainer()) != nil {
                self.commands = try [CommandEnvelope](from: decoder)
            } else {
                self.commands = try [CommandEnvelope(from: decoder)]
            }
        }
    }

    // MARK: - Helper Functions

    private static func handleMultipleInputFlags() -> ParseResult {
        let error = "Error: Multiple input flags specified (--stdin, --file, --json). Only one is allowed."
        axErrorLog(error)
        return ParseResult(jsonString: nil, sourceDescription: error, error: error)
    }

    private static func handleStdinInput() -> ParseResult {
        let stdInputHandle = FileHandle.standardInput
        let stdinData = stdInputHandle.readDataToEndOfFile()

        if let str = String(data: stdinData, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
           !str.isEmpty
        {
            axDebugLog("Successfully read \(str.count) characters from STDIN.")
            return ParseResult(jsonString: str, sourceDescription: "STDIN", error: nil)
        } else {
            let error = "No data received from STDIN or data was empty."
            axErrorLog("Failed to read from STDIN or received empty data.")
            return ParseResult(jsonString: nil, sourceDescription: "STDIN", error: error)
        }
    }

    private static func handleFileInput(
        filePath: String) -> ParseResult
    {
        let sourceDescription = "File: \(filePath)"

        do {
            let rawFileContent = try String(contentsOfFile: filePath, encoding: .utf8)
            let str = rawFileContent.trimmingCharacters(in: .whitespacesAndNewlines)

            if !str.isEmpty {
                axDebugLog("Successfully read \(str.count) characters from file: \(filePath)")
                return ParseResult(jsonString: str, sourceDescription: sourceDescription, error: nil)
            } else {
                let error = "File \(filePath) is empty or contains only whitespace."
                axWarningLog("File \(filePath) was empty or contained only whitespace.")
                return ParseResult(jsonString: nil, sourceDescription: sourceDescription, error: error)
            }
        } catch {
            let errorMsg = "Failed to read file \(filePath): \(error.localizedDescription)"
            axErrorLog("Error reading file \(filePath): \(error)")
            return ParseResult(jsonString: nil, sourceDescription: sourceDescription, error: errorMsg)
        }
    }

    private static func handleDirectPayload(
        directPayload: String?) -> ParseResult
    {
        let jsonString = directPayload?.trimmingCharacters(in: .whitespacesAndNewlines)
        axDebugLog("Using direct payload argument with \(jsonString?.count ?? 0) characters.")
        return ParseResult(jsonString: jsonString, sourceDescription: "Direct argument", error: nil)
    }

    private static func handleNoInput() -> ParseResult {
        let error = "No JSON input method specified"
        axErrorLog("No input method specified and no direct payload provided.")
        return ParseResult(jsonString: nil, sourceDescription: "No input", error: error)
    }
}
