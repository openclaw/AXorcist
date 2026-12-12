import ApplicationServices
import Testing
@testable import AXorcist

@Suite("Menu and path regressions", .tags(.safe))
@MainActor
struct Round24RegressionTests {
    @Test
    func `menu shortcuts decode Carbon masks through Element`() {
        for (mask, expected) in [(0, "⌘S"), (8, "S"), (1, "⇧⌘S"), (7, "⌃⌥⇧⌘S"), (15, "⌃⌥⇧S")] {
            var menu = self.node(100, "menu")
            menu.attributes = [
                "AXRole": .string("AXMenuItem"),
                "AXMenuItemCmdChar": .string("s"),
                "AXMenuItemCmdModifiers": .int(mask),
            ]
            #expect(menu.keyboardShortcut() == expected)
            menu.attributes?["AXMenuItemCmdChar"] = .string("")
            #expect(menu.keyboardShortcut() == nil)
        }
    }

    @Test
    func `omitted path depth reaches three edges but not four`() {
        let fourth = self.node(104, "fourth")
        let third = self.node(103, "third", children: [fourth])
        let root = self.node(
            100,
            "root",
            children: [self.node(101, "first", children: [self.node(102, "second", children: [third])])])
        #expect(self.jsonFind(root, "third")?.title() == "third")
        #expect(self.jsonFind(root, "fourth") == nil)
        #expect(self.jsonFind(root, "fourth", depth: 6)?.title() == "fourth")
        #expect(self.locatorFind(root, "third")?.title() == "third")
        #expect(self.locatorFind(root, "fourth") == nil)
        #expect(self.locatorFind(root, "fourth", depth: 6)?.title() == "fourth")
    }

    @Test
    func `omitted JSON steps prefer children then current element`() {
        let child = self.node(102, "child", children: [self.node(103, "near")])
        let root = self.node(101, "root", children: [child])
        let found = navigateToElementByJSONPathHint(from: root, jsonPathHint: [
            JSONPathHintComponent(attribute: "ROLE", value: "AXGroup"),
            JSONPathHintComponent(attribute: "TITLE", value: "near", depth: 1),
        ])
        #expect(found?.title() == "near")
        let fallback = self.node(105, "root", children: [self.node(106, "keep", role: "AXButton")])
        let kept = navigateToElementByJSONPathHint(from: fallback, jsonPathHint: [
            JSONPathHintComponent(attribute: "ROLE", value: "AXGroup"),
            JSONPathHintComponent(attribute: "TITLE", value: "keep", depth: 1),
        ])
        #expect(kept?.title() == "keep")
    }

    @Test
    func `omitted locator depth preserves existing matches before deeper ones`() {
        let deep = self.node(103, "target")
        let direct = self.node(104, "target")
        let first = self.node(101, "first", children: [self.node(102, "second", children: [deep])])
        let root = self.node(100, "root", children: [first, direct])
        #expect(self.locatorFind(root, "target") == direct)
        #expect(self.locatorFind(root, "target", depth: 2) == deep)
    }

    private func node(_ pid: Int32, _ title: String, role: String = "AXGroup", children: [Element] = []) -> Element {
        Element(
            AXUIElementCreateApplication(pid),
            attributes: ["AXRole": .string(role), "AXTitle": .string(title)],
            children: children,
            actions: [])
    }

    private func jsonFind(_ root: Element, _ title: String, depth: Int? = nil) -> Element? {
        navigateToElementByJSONPathHint(from: root, jsonPathHint: [
            JSONPathHintComponent(attribute: "TITLE", value: title, depth: depth),
        ])
    }

    private func locatorFind(_ root: Element, _ title: String, depth: Int? = nil) -> Element? {
        findDescendantAtPath(
            currentRoot: root,
            pathComponents: [
                PathStep(criteria: [Criterion(attribute: "AXTitle", value: title)], maxDepthForStep: depth),
            ],
            debugSearch: false,
            traversalOptions: AXTraversalOptions())
    }
}
