import XCTest

final class ProbeUITests: XCTestCase {
    override func setUp() { continueAfterFailure = true }

    func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name; a.lifetime = .keepAlways; add(a)
    }
    func log(_ s: String) { print("PROBE| " + s.replacingOccurrences(of: "\n", with: "\nPROBE| ")) }

    /// Scrolls until a row containing `text` is on screen, then taps it.
    @discardableResult func open(_ app: XCUIApplication, _ text: String) -> Bool {
        let row = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@ AND elementType IN %@", text,
            [XCUIElement.ElementType.cell.rawValue, XCUIElement.ElementType.button.rawValue, XCUIElement.ElementType.staticText.rawValue])).firstMatch
        for _ in 0..<6 {
            if row.waitForExistence(timeout: 2), row.isHittable { row.tap(); sleep(1); return true }
            app.swipeUp(velocity: .slow)
        }
        log("NOT FOUND: \(text)"); return false
    }

    func testSettings() {
        let app = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        app.launch()
        guard open(app, "General"), open(app, "Keyboard") else { shot("settings-fail"); log(app.debugDescription); return }
        shot("1-keyboard")
        open(app, "Keyboards")
        shot("2-keyboards")
        guard open(app, "Zhuyin") else { shot("zhuyin-fail"); log(app.debugDescription); return }
        shot("3-zhuyin-layouts")
        for t in app.staticTexts.allElementsBoundByIndex.prefix(40) { log("layout text: \(t.label)") }
        open(app, "Dynamic")
        shot("4-after-dynamic")
        sleep(2)
    }

    func testKeyboard() {
        let app = XCUIApplication()
        app.launch()
        let editor = app.textViews["editor"]
        XCTAssertTrue(editor.waitForExistence(timeout: 15))
        if !app.keyboards.firstMatch.waitForExistence(timeout: 5) { editor.tap(); sleep(2) }
        shot("5-keyboard")
        let kb = app.keyboards.firstMatch
        guard kb.exists else { log("NO KEYBOARD"); return }
        log("keyboard frame \(kb.frame)")
        log(kb.debugDescription)
        for symbol in ["ㄅ", "ㄚ", "ˋ", "ㄅ", "ㄚ"] {
            let key = kb.descendants(matching: .any).matching(NSPredicate(format: "label == %@", symbol)).firstMatch
            guard key.exists else { log("no key \(symbol)"); shot("missing-\(symbol)"); continue }
            let f = key.frame
            app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: f.midX, dy: f.midY)).tap()
            log("tap \(symbol) \(f) -> \(String(describing: editor.value))")
            shot("6-after-\(symbol)")
        }
        log(kb.debugDescription)
    }
}
