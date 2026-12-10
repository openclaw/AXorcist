import AppKit
import Testing
@testable import AXorcist

@Suite("Omitted JSON depth", .tags(.safe))
struct OmittedJSONDepthTests {
    @Test
    @MainActor
    func `omitted group matches the child before the current group`() throws {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        app.finishLaunching()
        let near = NSButton(title: "NearButton", target: nil, action: nil)
        near.setAccessibilityIdentifier("NearButton")
        let groupA = NSView(frame: NSRect(x: 0, y: 0, width: 80, height: 80))
        groupA.setAccessibilityElement(true)
        groupA.setAccessibilityRole(.group)
        groupA.setAccessibilityIdentifier("GroupA")
        groupA.addSubview(near)
        let rootView = NSView(frame: NSRect(x: 0, y: 0, width: 80, height: 80))
        rootView.setAccessibilityElement(true)
        rootView.setAccessibilityRole(.group)
        rootView.setAccessibilityIdentifier("ChildFirstRoot")
        rootView.addSubview(groupA)
        let window = NSWindow(
            contentRect: NSRect(x: 40, y: 40, width: 120, height: 120),
            styleMask: [.titled],
            backing: .buffered,
            defer: false)
        window.contentView = rootView
        window.orderFrontRegardless()

        let root = try #require(findIdentifier("ChildFirstRoot", in: Element(AXUIElementCreateApplication(getpid()))))
        let found = navigateToElementByJSONPathHint(
            from: root,
            jsonPathHint: [
                JSONPathHintComponent(attribute: "ROLE", value: "AXGroup"),
                JSONPathHintComponent(attribute: "IDENTIFIER", value: "NearButton", depth: 1),
            ])
        #expect(found?.attribute(Attribute<String>("AXIdentifier")) == "NearButton")
    }

    @Test
    @MainActor
    func `omitted group stays on the current element before a deeper group`() throws {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        app.finishLaunching()
        let keep = NSButton(title: "KeepButton", target: nil, action: nil)
        keep.setAccessibilityIdentifier("KeepButton")
        let deep = NSView(frame: NSRect(x: 0, y: 0, width: 40, height: 40))
        deep.setAccessibilityElement(true)
        deep.setAccessibilityRole(.group)
        deep.setAccessibilityIdentifier("DeepGroup")
        let scroll = NSScrollView(frame: NSRect(x: 0, y: 0, width: 80, height: 80))
        scroll.setAccessibilityElement(true)
        scroll.setAccessibilityRole(.scrollArea)
        scroll.documentView = deep
        let rootView = NSView(frame: NSRect(x: 0, y: 0, width: 80, height: 80))
        rootView.setAccessibilityElement(true)
        rootView.setAccessibilityRole(.group)
        rootView.setAccessibilityIdentifier("FallbackRoot")
        rootView.addSubview(keep)
        rootView.addSubview(scroll)
        let window = NSWindow(
            contentRect: NSRect(x: 80, y: 80, width: 120, height: 120),
            styleMask: [.titled],
            backing: .buffered,
            defer: false)
        window.contentView = rootView
        window.orderFrontRegardless()

        let root = try #require(findIdentifier("FallbackRoot", in: Element(AXUIElementCreateApplication(getpid()))))
        let found = navigateToElementByJSONPathHint(
            from: root,
            jsonPathHint: [
                JSONPathHintComponent(attribute: "ROLE", value: "AXGroup"),
                JSONPathHintComponent(attribute: "IDENTIFIER", value: "KeepButton", depth: 1),
            ])
        #expect(found?.attribute(Attribute<String>("AXIdentifier")) == "KeepButton")
    }
}

@MainActor
private func findIdentifier(_ wanted: String, in element: Element) -> Element? {
    if element.attribute(Attribute<String>("AXIdentifier")) == wanted {
        return element
    }
    for child in element.children() ?? [] {
        if let match = findIdentifier(wanted, in: child) {
            return match
        }
    }
    return nil
}
