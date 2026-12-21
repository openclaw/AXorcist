import Testing
@testable import AXorcist

@MainActor
struct BatchDispatchTests {
    @Test
    func `A nested batch fails without preventing later commands from running`() throws {
        let axorcist = AXorcist()
        let invalid = AXCommand.collectAll(CollectAllCommand(pid: 0))
        let direct = axorcist.runCommand(AXCommandEnvelope(commandID: "direct", command: invalid))
        let directError = try #require(direct.error)
        #expect(directError.code == .invalidParameter)

        let batch = AXBatchCommand(commands: [
            .init(commandID: "inner", command: .batch(AXBatchCommand(commands: []))),
            .init(commandID: "later", command: invalid),
        ])
        let response = axorcist.runCommand(AXCommandEnvelope(commandID: "outer", command: .batch(batch)))
        let error = try #require(response.error)
        #expect(error.code == .batchOperationFailed)
        #expect(error.message == "HandleBatch: One or more sub-commands failed. Errors: " +
            "Sub-command inner ('batch') failed: Nested batch commands are not supported " +
            "within a single batch operation.; Sub-command later ('collectAll') failed: \(directError.message)")
        #expect(response.payload == nil)
    }

    @Test
    func `Empty batch returns a successful empty result`() throws {
        let response = AXorcist().handleBatchCommands(command: AXBatchCommand(commands: []))
        let payload = try #require(response.payload?.value as? BatchResponsePayload)
        #expect(payload.results?.isEmpty == true)
        #expect(payload.errors == nil)
    }
}
