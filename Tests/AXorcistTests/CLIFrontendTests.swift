import Foundation
import Testing
@testable import axorc
@testable import AXorcist

@Suite("axorc user-facing CLI", .tags(.safe), .serialized)
nonisolated struct CLIFrontendTests {
    @Test(arguments: [(15, "Accessibility"), (26, "Accessibility"), (27, "Device Control and Data Access")])
    @MainActor
    func `Permissions guidance names the OS Settings row`(majorVersion: Int, row: String) {
        #expect(CLIFrontend.accessibilitySettingsPath(majorVersion: majorVersion) ==
            "System Settings > Privacy & Security > \(row)")
    }

    @Test
    func `Help and version are discoverable`() throws {
        let help = try runAXORCCommand(arguments: ["--help", "--not-a-real-flag"])
        #expect(help.exitCode == 0)
        #expect(help.output?.contains("COMMANDS:") == true)
        #expect(help.output?.contains("permissions") == true)
        #expect(help.errorOutput?.isEmpty ?? true)

        let version = try runAXORCCommand(arguments: ["--version"])
        #expect(version.exitCode == 0)
        #expect(version.output?.hasPrefix("axorc 0.") == true)
        #expect(version.errorOutput?.isEmpty ?? true)
    }

    @Test
    func `Subcommand help ignores other arguments`() throws {
        let result = try runAXORCCommand(arguments: ["find", "--garbage", "--help"])
        #expect(result.exitCode == 0)
        #expect(result.output?.contains("USAGE: axorc find") == true)
        #expect(result.errorOutput?.isEmpty ?? true)
    }

    @Test(arguments: ["help", "permissions", "tree", "find", "raw"])
    func `subcommand help`(command: String) throws {
        let result = try runAXORCCommand(arguments: [command, "--help"])
        #expect(result.exitCode == 0)
        #expect(result.output?.contains("USAGE:") == true)
        #expect(result.errorOutput?.isEmpty ?? true)
    }

    @Test
    func `blank options fail before lookup`() throws {
        #expect(!Thread.isMainThread, "Subprocess waits must leave the main actor free for observer callbacks")
        let app = "org.example.missing"
        for (command, options) in [
            ("tree", ["app", "role", "depth"]),
            ("find", ["app", "role", "title", "identifier", "value", "attribute", "depth"]),
            ("raw", ["file", "json", "timeout"]),
        ] {
            for name in options {
                var arguments = [command]
                if command != "raw", name != "app" { arguments += ["--app", app] }
                if command == "find", name != "title" { arguments += ["--title", "fixture"] }
                let flag = "--\(name)"
                for suffix in [[flag], [flag, ""], [flag, " \t"], ["\(flag)="]] {
                    let result = try runAXORCCommand(arguments: arguments + suffix)
                    #expect(result.exitCode == 2)
                    let diagnostic = command == "raw" ? result.output : result.errorOutput
                    #expect(diagnostic?.contains(flag) == true)
                }
            }
        }
        let repeated = try runAXORCCommand(arguments: ["--file=", "--file", "missing.json"])
        #expect(repeated.exitCode == 2)
    }

    @Test
    @MainActor
    func `raw selectors fail before batch dispatch`() throws {
        for field in [
            #""path_hint":null"#, #""path_hint":[]"#, #""attributes":[]"#,
            #""locator":{"computed_name_contains":"Save"}"#, #""locator":{"require_action":"AXPress"}"#,
            #""locator":{"descendant_criteria":{"AXRole":"AXButton"}}"#,
            #""locator":{"criteria":[]}"#, #""locator":{}"#,
            #""path_hint":[" "]"#, #""application":" ""#, #""application":null"#, #""pid":null"#,
            #""locator":{"criteria":[{"attribute":"AXTitle","value":""}]}"#,
            #""locator":{"path_from_root":[{"attribute":" ","value":"Back"}]}"#,
            #""locator":null"#, #""locator":{"criteria":null}"#, #""locator":{"path_from_root":null}"#,
            #""filter_criteria":{"AXRole":" "}"#, #""attributes":[" " ]"#,
        ] {
            let child = #"{"command_id":"write","command":"performAction","action_name":"AXPress",\#(field)}"#
            let batch = #"{"command_id":"batch","command":"batch","sub_commands":[\#(child)]}"#
            #expect(throws: DecodingError.self) {
                try InputHandler.decodeCommands(from: Data(batch.utf8))
            }
        }
        let limits = #"{"command_id":"query","command":"query","max_depth":null,"max_elements":null}"#
        #expect(try InputHandler.decodeCommands(from: Data(limits.utf8)).count == 1)
        let clear = #"{"command_id":"clear","command":"setFocusedValue","action_value":""}"#
        #expect(try InputHandler.decodeCommands(from: Data(clear.utf8)).count == 1)
    }

    @Test
    func `Unknown commands use usage exit status and stderr`() throws {
        let result = try runAXORCCommand(arguments: ["frobnicate"])
        #expect(result.exitCode == 2)
        #expect(result.output?.isEmpty ?? true)
        #expect(result.errorOutput?.contains("Unknown command 'frobnicate'") == true)
        #expect(result.errorOutput?.contains("axorc --help") == true)
    }

    @Test
    func `Find validates required options before Accessibility access`() throws {
        let missingApp = try runAXORCCommand(arguments: ["find", "--role", "AXButton"])
        #expect(missingApp.exitCode == 2)
        #expect(missingApp.errorOutput?.contains("Missing required option --app") == true)

        let missingCriteria = try runAXORCCommand(arguments: ["find", "--app", "Finder"])
        #expect(missingCriteria.exitCode == 2)
        #expect(missingCriteria.errorOutput?.contains("Provide at least one") == true)
    }

    @Test
    func `Permissions JSON is stable and truthful`() throws {
        let result = try runAXORCCommand(arguments: ["permissions", "--json"])
        #expect(result.exitCode == 0 || result.exitCode == 1)
        #expect(result.errorOutput?.isEmpty ?? true)

        let data = try #require(result.output?.data(using: .utf8))
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(object["accessibility"] is Bool)
    }

    @Test
    func `Raw subcommand and legacy invocation both execute JSON`() throws {
        let payload = "{\"command_id\":\"compat\",\"command\":\"ping\"}"
        let raw = try runAXORCCommand(arguments: ["raw", payload])
        let legacy = try runAXORCCommand(arguments: [payload])
        let whitespacePrefixedLegacy = try runAXORCCommand(arguments: [" \n\t\(payload)"])

        #expect(raw.exitCode == 0)
        #expect(legacy.exitCode == 0)
        #expect(whitespacePrefixedLegacy.exitCode == 0)
        #expect(raw.output?.contains("\"success\":true") == true)
        #expect(legacy.output?.contains("\"success\":true") == true)
        #expect(whitespacePrefixedLegacy.output?.contains("\"success\":true") == true)
    }

    @Test
    func `Malformed raw commands fail with JSON on stdout`() throws {
        let result = try runAXORCCommand(arguments: ["raw", "{\"command\":\"ping\"}"])
        #expect(result.exitCode == 1)
        #expect(result.errorOutput?.isEmpty ?? true)

        let data = try #require(result.output?.data(using: .utf8))
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(object["success"] as? Bool == false)
        #expect(object["command_id"] as? String == "decode_error")
    }

    @Test
    func `JSON mode preserves operation failures as JSON`() throws {
        let result = try runAXORCCommand(arguments: [
            "find",
            "--app", "com.example.axorc.missing",
            "--role", "AXApplication",
            "--json",
        ])

        #expect(result.exitCode == 1)
        #expect(result.errorOutput?.isEmpty ?? true)
        let data = try #require(result.output?.data(using: .utf8))
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(object["status"] as? String == "error")
        #expect(object["error"] is String)
    }

    @Test
    @MainActor
    func `raw responses preserve machine readable AX error codes`() throws {
        let handlerResponse = HandlerResponse(from: .errorResponse(
            message: "Action is not supported",
            code: .actionNotSupported))
        let json = finalizeAndEncodeResponse(
            commandId: "unsupported-action",
            commandType: "performAction",
            handlerResponse: handlerResponse,
            debugCLI: false,
            commandDebugLogging: false)

        let data = try #require(json.data(using: .utf8))
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(object["status"] as? String == "error")
        #expect(object["error"] as? String == "Action is not supported")
        #expect(object["error_code"] as? String == "action_not_supported")
    }

    @Test
    func `Raw argument failures remain structured JSON`() throws {
        let result = try runAXORCCommand(arguments: ["raw", "--file"])

        #expect(result.exitCode == 2)
        #expect(result.errorOutput?.isEmpty ?? true)
        let data = try #require(result.output?.data(using: .utf8))
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(object["success"] as? Bool == false)
        #expect(object["command_id"] as? String == "argument_error")
    }

    @Test
    func `Raw attached JSON options execute normally`() throws {
        let payload = #"{"command_id":"attached","command":"ping"}"#
        let result = try runAXORCCommand(arguments: ["raw", "--json=\(payload)"])
        #expect(result.exitCode == 0)
        let data = try #require(result.output?.data(using: .utf8))
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(object["command_id"] as? String == "attached")
        #expect(object["success"] as? Bool == true)
    }

    @Test
    func `Raw extra positional arguments fail before dispatch`() throws {
        let payload = #"{"command_id":"excess","command":"ping"}"#
        let result = try runAXORCCommand(arguments: ["raw", payload, "unexpected"])
        #expect(result.exitCode == 2)
        let data = try #require(result.output?.data(using: .utf8))
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(object["command_id"] as? String == "argument_error")
        #expect(object["success"] as? Bool == false)
    }

    @Test
    @MainActor
    func `Human output visibly escapes terminal controls`() {
        let input = "title\nnext\t\u{1B}]52;clipboard\u{7}"
        let sanitized = CLIFrontend.sanitizeForTerminal(input)

        #expect(sanitized == "title\\nnext\\t\\u{1B}]52;clipboard\\u{7}")
    }

    @Test
    @MainActor
    func `Filtered tree output does not invent ancestry`() throws {
        let object: [String: Any] = [
            "data": [
                "elements": [
                    ["brief_description": "Sibling", "path": ["root", "first"]],
                    ["brief_description": "Unrelated deep match", "path": ["root", "second", "child"]],
                ],
            ],
        ]

        #expect(try CLIFrontend.renderFlatTree(object) == "Sibling\nUnrelated deep match")
    }
}
