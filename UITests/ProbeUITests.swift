import XCTest

final class ProbeUITests: XCTestCase {
    override func setUp() { continueAfterFailure = true }

    func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name; a.lifetime = .keepAlways; add(a)
    }
    func log(_ s: String) { print("PROBE| " + s.replacingOccurrences(of: "\n", with: "\nPROBE| ")) }

    /// Logs and photographs the rows on the current Settings page.
    func page(_ app: XCUIApplication, _ name: String) {
        shot(name)
        log("== \(name): " + app.cells.allElementsBoundByIndex.prefix(60).map { "[\($0.identifier)|\($0.label)]" }.joined(separator: " "))
    }

    /// Taps the first table row whose label or identifier contains `text`, scrolling down to find it.
    @discardableResult func open(_ app: XCUIApplication, _ text: String, scrolls: Int = 8) -> Bool {
        let match = NSPredicate(format: "label CONTAINS[c] %@ OR identifier CONTAINS[c] %@", text, text)
        for _ in 0...scrolls {
            for row in [app.cells.matching(match).firstMatch, app.cells.containing(match).firstMatch, app.cells.staticTexts.matching(match).firstMatch] {
                if row.exists, row.isHittable { row.tap(); sleep(2); return true }
            }
            if scrolls > 0 { app.swipeUp(velocity: .slow) }
        }
        log("NOT FOUND: \(text)"); return false
    }

    func test1Settings() {
        let app = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        app.launch(); sleep(3)
        guard open(app, "General"), open(app, "Keyboard") else { page(app, "settings-fail"); return }
        let list = app.cells["KEYBOARDS"]
        guard list.waitForExistence(timeout: 10) else { page(app, "no-keyboards-row"); return }
        list.tap(); sleep(2)
        page(app, "1-keyboards")
        if !app.cells.containing(NSPredicate(format: "label CONTAINS[c] 'Zhuyin'")).firstMatch.exists,
           !app.cells.matching(NSPredicate(format: "label CONTAINS[c] 'Zhuyin'")).firstMatch.exists {
            open(app, "Add New Keyboard", scrolls: 1)
            page(app, "2-add")
            if !open(app, "Chinese, Traditional") { open(app, "Traditional") }
            page(app, "3-traditional")
            open(app, "Zhuyin", scrolls: 2)
            page(app, "4-zhuyin-ticked")
            let done = app.navigationBars.buttons.matching(NSPredicate(format: "label IN {'Done','Add','checkmark'} OR identifier IN {'Done','Add','checkmark'}")).firstMatch
            if done.exists { done.tap(); sleep(2) } else { log("no Done: \(app.navigationBars.buttons.allElementsBoundByIndex.map(\.label))") }
            page(app, "5-keyboards-after")
        }
        open(app, "Zhuyin", scrolls: 1)
        page(app, "6-layouts")
        open(app, "Dynamic", scrolls: 1)
        page(app, "7-dynamic")
        app.navigationBars.buttons.firstMatch.tap(); sleep(2)
        page(app, "8-end")
    }

    func test2Keyboard() {
        let app = XCUIApplication()
        app.launch()
        let editor = app.textViews["editor"]
        XCTAssertTrue(editor.waitForExistence(timeout: 15))
        if !app.keyboards.firstMatch.waitForExistence(timeout: 8) { editor.tap(); sleep(3) }
        func key(_ s: String) -> XCUIElement { app.keyboards.descendants(matching: .any).matching(NSPredicate(format: "label == %@", s)).firstMatch }
        for i in 0..<4 where !key("ㄅ").exists {
            shot("9-before-switch-\(i)")
            let globe = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'next keyboard' OR identifier CONTAINS[c] 'next keyboard'")).firstMatch
            guard globe.exists else { log("no globe: \(app.buttons.allElementsBoundByIndex.map { $0.identifier + "|" + $0.label })"); break }
            globe.tap(); sleep(2)
        }
        shot("10-zhuyin")
        log(app.debugDescription)
        for (i, symbol) in ["ㄅ", "ㄚ", "ˋ", "ㄅ", "ㄚ"].enumerated() {
            let k = key(symbol)
            guard k.exists else { log("no key \(symbol)"); shot("11-missing-\(i)"); continue }
            let f = k.frame
            app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: f.midX, dy: f.midY)).tap()
            usleep(700_000)
            log("tap \(symbol) \(f) -> \(String(describing: editor.value))")
            shot("11-after-\(i)")
            log("keys: " + app.keyboards.keys.allElementsBoundByIndex.map { "\($0.label)\($0.frame)" }.joined(separator: " "))
        }
        log("END\n" + app.debugDescription)
    }
}
