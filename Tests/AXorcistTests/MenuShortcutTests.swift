import Testing
@testable import AXorcist

@Suite("Menu shortcuts", .tags(.safe))
struct MenuShortcutTests {
    @Test
    func `carbon mask includes implied command`() {
        #expect(formatMenuItemShortcut(cmdChar: "s", modifiers: 0) == "⌘S")
        #expect(formatMenuItemShortcut(cmdChar: "s", modifiers: 8) == "S")
        #expect(formatMenuItemShortcut(cmdChar: "s", modifiers: 1) == "⇧⌘S")
        #expect(formatMenuItemShortcut(cmdChar: "s", modifiers: 9) == "⇧S")
        #expect(formatMenuItemShortcut(cmdChar: "s", modifiers: nil) == "S")
        #expect(formatMenuItemShortcut(cmdChar: "", modifiers: 0).isEmpty)
    }
}
