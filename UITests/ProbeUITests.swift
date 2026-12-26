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
            for row in [app.cells.matching(match).firstMatch, app.cells.containing(match).firstMatch, app.cells.staticTexts.matching(match).firstMatch, app.buttons.matching(match).firstMatch, app.staticTexts.matching(match).firstMatch] {
                if row.exists, row.isHittable { row.tap(); sleep(2); return true }
            }
            if scrolls > 0 { app.swipeUp(velocity: .slow) }
        }
        log("NOT FOUND: \(text)"); return false
    }

    /// General > Keyboard stays blank on this simulator (KeyboardSettings plugin path fails to load).
    /// The same page opens from the keyboard switcher's "Keyboard Settings…" row.
    @discardableResult func openKeyboardSettingsFromSwitcher() -> Bool {
        let probe = XCUIApplication()
        probe.launch()
        let editor = probe.textViews["editor"]
        guard editor.waitForExistence(timeout: 15) else { log("no editor"); return false }
        if !probe.keyboards.firstMatch.waitForExistence(timeout: 8) { editor.tap(); sleep(2) }
        // Long-press Next keyboard. The emoji key opens the emoji keyboard instead of the switcher.
        let next = probe.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'next keyboard' OR identifier CONTAINS[c] 'next keyboard'")).firstMatch
        guard next.waitForExistence(timeout: 4) else { log("no switcher key"); shot("switcher-missing"); return false }
        next.press(forDuration: 1.2)
        sleep(1)
        let settingsRow = probe.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] 'Keyboard Settings'")).firstMatch
        guard settingsRow.waitForExistence(timeout: 5) else { shot("no-keyboard-settings-row"); log(probe.debugDescription); return false }
        settingsRow.tap(); sleep(3)
        return true
    }

    func test1Settings() {
        let app = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        app.launch(); sleep(3)
        var list = app.cells["KEYBOARDS"]
        if open(app, "General"), open(app, "Keyboard") {
            _ = list.waitForExistence(timeout: 6)
        }
        if !list.exists {
            page(app, "settings-keyboard-blank")
            guard openKeyboardSettingsFromSwitcher() else { page(app, "settings-fail"); return }
            list = app.cells["KEYBOARDS"]
            // The switcher opens Settings on the Keyboards page itself, or on the row that leads to it.
            if !list.waitForExistence(timeout: 4) {
                list = app.buttons["KEYBOARDS"]
                _ = list.waitForExistence(timeout: 6)
            }
        }
        guard list.exists else { page(app, "no-keyboards-row"); return }
        // Switcher path lands on the Keyboard page; open the installed-keyboard list.
        if !app.buttons["AddNewKeyboard"].exists && !app.staticTexts["Add New Keyboard"].exists {
            list.tap(); sleep(2)
        }
        page(app, "1-keyboards")
        let zhuyin = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] 'Zhuyin'")).firstMatch
        if !zhuyin.exists {
            open(app, "Add New Keyboard", scrolls: 1)
            page(app, "2-add")
            // The language list is long; search so Chinese, Traditional is on screen.
            let search = app.searchFields.firstMatch
            if search.waitForExistence(timeout: 3) {
                search.tap()
                search.typeText("Chinese, Traditional")
                sleep(1)
            }
            if !open(app, "Chinese, Traditional") { open(app, "Traditional") }
            page(app, "3-traditional")
            // iOS 26 lists each Zhuyin layout as its own row. Pick Dynamic, not Standard.
            if !open(app, "Zhuyin – Dynamic", scrolls: 2) && !open(app, "Zhuyin - Dynamic", scrolls: 1) {
                open(app, "Dynamic", scrolls: 2)
            }
            page(app, "4-zhuyin-ticked")
            let done = app.descendants(matching: .any).matching(NSPredicate(format: "label IN {'Done','Add'} OR identifier IN {'Done','Add'}")).firstMatch
            if done.exists { done.tap(); sleep(2) } else { log("no Done") }
            page(app, "5-keyboards-after")
        }
        // If an older Zhuyin row is present, open it and choose Dynamic when that page exists.
        if app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] 'Zhuyin'")).firstMatch.exists {
            open(app, "Zhuyin", scrolls: 1)
            page(app, "6-layouts")
            if app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] 'Dynamic'")).firstMatch.exists {
                open(app, "Dynamic", scrolls: 1)
            }
            page(app, "7-dynamic")
        }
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

    /// Times the same press-and-drag call testA uses, on a plain view that records touch down and up.
    func testDragCalibration() {
        let app = XCUIApplication()
        app.launchArguments = ["-calibrate"]
        app.launch()
        let logView = app.textViews["touchlog"]
        XCTAssertTrue(logView.waitForExistence(timeout: 10))
        func point(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate { app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y)) }
        // Same distances and requested durations as testA_slides. Horizontal drag across the plain view.
        for distance in [15, 25, 35, 50] as [CGFloat] {
            for ms in [50, 100, 200, 500] as [CGFloat] {
                let before = (logView.value as? String) ?? ""
                let a = point(80, 520), b = point(80 + distance, 520)
                let start = Date()
                a.press(forDuration: 0.01, thenDragTo: b, withVelocity: XCUIGestureVelocity(distance / ms * 1000), thenHoldForDuration: 0)
                let call = Date().timeIntervalSince(start)
                // Touch delivery can trail the gesture call.
                usleep(300_000)
                let after = (logView.value as? String) ?? ""
                let fresh = String(after.dropFirst(before.count))
                let rows = fresh.split(separator: "\n").map(String.init).filter { $0.hasPrefix("TOUCH|") }
                let down = rows.first { $0.hasPrefix("TOUCH|down|") }
                let up = rows.last { $0.hasPrefix("TOUCH|up|") || $0.hasPrefix("TOUCH|cancel|") }
                func parts(_ s: String?) -> [String] { s?.split(separator: "|").map(String.init) ?? [] }
                let d = parts(down), u = parts(up)
                let dt: String
                if d.count == 5, u.count == 5, let t0 = Double(d[2]), let t1 = Double(u[2]) {
                    dt = String(format: "%.1f", (t1 - t0) * 1000)
                } else { dt = "missing" }
                print("DATA|dragcal|req\(Int(distance))|ms\(Int(ms))|actualMs\(dt)|down \(d.dropFirst(3).joined(separator: ","))|up \(u.dropFirst(3).joined(separator: ","))|events \(rows.count)|call \(String(format: "%.2f", call))")
                if down == nil || up == nil { print("DATA|dragcal-raw|ms\(Int(ms))|\(fresh.replacingOccurrences(of: "\n", with: " / "))") }
            }
        }
    }

    /// Taps the centre of every visible Zhuyin key once and records the symbol that appears.
    func testKeyCenters() {
        let app = XCUIApplication()
        app.launch()
        let editor = app.textViews["editor"]
        XCTAssertTrue(editor.waitForExistence(timeout: 15))
        if !app.keyboards.firstMatch.waitForExistence(timeout: 8) { editor.tap(); sleep(2) }
        for _ in 0..<4 where !app.keyboards.keys["ㄅ"].exists {
            app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'next keyboard' OR identifier CONTAINS[c] 'next keyboard'")).firstMatch.tap(); sleep(1)
        }
        func typed() -> String { (editor.value as? String ?? "") }
        func clear() { app.buttons["clear"].tap(); usleep(400_000) }
        func tapCenter(_ key: XCUIElement) {
            let f = key.frame
            app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: f.midX, dy: f.midY)).tap()
            usleep(350_000)
        }
        func visibleKeys() -> [XCUIElement] {
            app.keyboards.keys.allElementsBoundByIndex.filter { $0.frame.width > 1 && !$0.label.hasPrefix("Padding") }
        }
        // First page, empty field.
        for key in visibleKeys() {
            clear()
            let label = key.label
            let frame = key.frame
            tapCenter(key)
            print("DATA|keycenter|initial|\(label)|\(typed())|\(Int(frame.midX)),\(Int(frame.midY))")
        }
        // Second page: type ㄅ first so finals and tones are showing, then tap each key.
        clear()
        let bo = app.keyboards.keys["ㄅ"]
        XCTAssertTrue(bo.waitForExistence(timeout: 4))
        tapCenter(bo)
        let second = visibleKeys()
        for key in second {
            clear()
            tapCenter(app.keyboards.keys["ㄅ"])
            let label = key.label
            let frame = key.frame
            // Re-query after the page change; the stored element can go stale.
            let live = app.keyboards.keys[label]
            tapCenter(live.exists ? live : key)
            print("DATA|keycenter|afterㄅ|\(label)|\(typed())|\(Int(frame.midX)),\(Int(frame.midY))")
        }
        shot("key-centers-done")
    }
}
