import Foundation
import Testing
@testable import AXorcist

@Suite("Path depth", .tags(.safe))
struct PathDepthTests {
    @Test
    func `omitted depth uses the documented default`() throws {
        let json = Data(#"{"attribute":"role","value":"AXButton"}"#.utf8)
        let component = try JSONDecoder().decode(JSONPathHintComponent.self, from: json)
        #expect(component.depth == nil)
        #expect(JSONPathHintComponent.resolvedDepth(component.depth) == 3)
        #expect(JSONPathHintComponent.resolvedDepth(5) == 5)
        #expect(JSONPathHintComponent.locatorSearchDepth(for: nil) == 2)
        #expect(JSONPathHintComponent.locatorSearchDepth(for: 5) == 5)
    }
}
