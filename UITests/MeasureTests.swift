import XCTest

/// Black-box measurements of the built-in "Zhuyin – Dynamic" keyboard. Run after `ProbeUITests/test1Settings`.
/// Every result is one line starting with `DATA|`, comma separated.
final class MeasureTests: XCTestCase {
    var app: XCUIApplication!
    var initial: [String: CGRect] = [:], final: [String: CGRect] = [:]
    var editor: XCUIElement { app.textViews["editor"] }

    override func setUp() {
        continueAfterFailure = true
        app = XCUIApplication(); app.launch()
        XCTAssertTrue(editor.waitForExistence(timeout: 20))
        _ = app.keyboards.firstMatch.waitForExistence(timeout: 10)
        for _ in 0..<4 where !app.keyboards.keys["ㄅ"].exists {
            app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'next keyboard' OR identifier CONTAINS[c] 'next keyboard'")).firstMatch.tap(); sleep(1)
        }
        initial = frames(); tap(initial["ㄅ"]!); final = frames(); clear()
        XCTAssertNotNil(initial["ㄅ"]); XCTAssertNotNil(final["ㄚ"], "second page not shown")
    }
    func frames() -> [String: CGRect] {
        var out: [String: CGRect] = [:]
        // Bound-by-index key snapshots failed when the list shrank (index 29 missing after space).
        // Look the keys this probe types up by label.
        let wanted = ["ㄅ","ㄆ","ㄇ","ㄈ","ㄉ","ㄊ","ㄋ","ㄌ","ㄍ","ㄎ","ㄏ","ㄐ","ㄑ","ㄒ","ㄓ","ㄔ","ㄕ","ㄖ","ㄗ","ㄘ","ㄙ","ㄧ","ㄨ","ㄩ","ㄚ","ㄛ","ㄜ","ㄝ","ㄞ","ㄟ","ㄠ","ㄡ","ㄢ","ㄣ","ㄤ","ㄥ","ㄦ","ˊ","ˋ","˙","三聲、"," "]
        for label in wanted {
            let k = app.keyboards.keys[label]
            if k.exists, k.frame.width > 1 { out[label] = k.frame }
        }
        // Observed accessibility label of the third-tone key is 三聲、, not ˇ.
        if out["ˇ"] == nil, let tone = out["三聲、"] ?? out.first(where: { $0.key.hasPrefix("三聲") })?.value { out["ˇ"] = tone }
        // Space is the first-tone key. Its label may be " " or "". Store the frame from identifier space.
        if out[" "] == nil || out[""] == nil {
            let space = app.keyboards.keys["space"]
            if space.exists, space.frame.width > 1 {
                out[" "] = space.frame
                out[""] = space.frame
            }
        }
        return out
    }
    func point(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate { app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y)) }
    func tap(_ f: CGRect) { point(f.midX, f.midY).tap() }
    func clear() { app.buttons["clear"].tap() }
    func typed() -> String { (editor.value as? String ?? "").replacingOccurrences(of: " ", with: "") }
    func data(_ parts: Any...) { print("DATA|" + parts.map { "\($0)" }.joined(separator: ",")) }
    /// Types `prefix` with centred taps. The page is `final` after any initial or medial.
    func prefix(_ s: String) { for c in s { tap((typed().isEmpty ? initial : final)[String(c)]!) } }

    /// Does a quick touch that slides off a key count as the key pressed or the key released on?
    func testA_slides() {
        // context, key pressed, direction
        let cases: [(String, String, CGVector)] = [("", "ㄆ", .init(dx: 1, dy: 0)), ("", "ㄊ", .init(dx: 0, dy: 1)), ("ㄅ", "ㄡ", .init(dx: -1, dy: 0)),
                                                   ("ㄅ", "ㄠ", .init(dx: 0, dy: 1)), ("ㄒ", "ㄩ", .init(dx: -1, dy: 0))]
        for (context, key, d) in cases {
            for distance in [15, 25, 35, 50] as [CGFloat] {
                for ms in [50, 100, 200, 500] as [CGFloat] {
                    clear(); prefix(context)
                    guard let f = (context.isEmpty ? initial : final)[key] else { data("slide", "missing", context, key); continue }
                    let a = point(f.midX, f.midY), b = point(f.midX + d.dx * distance, f.midY + d.dy * distance)
                    let start = Date()
                    a.press(forDuration: 0.01, thenDragTo: b, withVelocity: XCUIGestureVelocity(distance / ms * 1000), thenHoldForDuration: 0)
                    data("slide", context, key, "dx\(Int(d.dx * distance))", "dy\(Int(d.dy * distance))", "ms\(Int(ms))", typed(), String(format: "call%.2f", Date().timeIntervalSince(start)))
                }
            }
        }
    }

    /// Steps across the line between two keys. Same line, different context: does the border move?
    func testB_borders() {
        // name, contexts, first key, second key
        let cases: [(String, [String], String, String)] = [
            ("h", [""], "ㄅ", "ㄆ"), ("h", [""], "ㄖ", "ㄗ"), ("v", [""], "ㄉ", "ㄑ"), ("v", [""], "ㄐ", "ㄕ"),
            ("h", ["ㄅ", "ㄐ", "ㄌ"], "ㄨ", "ㄩ"),   // ㄅㄩ and ㄐㄨ do not exist, ㄌ takes both
            ("h", ["ㄅ", "ㄓ"], "ㄧ", "ㄨ"),          // ㄅ takes both, ㄓㄧ does not exist
            ("v", ["ㄅ", "ㄓ"], "ㄠ", "ㄧ"),
            ("h", ["ㄅ", "ㄉ"], "ㄚ", "ㄛ"),          // ㄉㄛ does not exist
            ("h", ["ㄅㄚ"], "ˇ", "ˋ"), ("h", ["ㄅㄚ"], "ˋ", "˙")]
        for (axis, contexts, one, two) in cases {
            for context in contexts {
                let page = context.isEmpty ? initial : final
                guard let a = page[one] ?? page.first(where: { $0.key.contains(one) })?.value ?? (one == "ˇ" ? page.first { $0.key.hasPrefix("三聲") }?.value : nil), let b = page[two] else { data("border", "missing", one, two); continue }
                for step in stride(from: -15, through: 15, by: 3) as StrideThrough<CGFloat> {
                    clear(); prefix(context)
                    // Vertical borders: walk down at an x that is inside both keys.
                    let x = axis == "h" ? (a.maxX + b.minX) / 2 + step : (max(a.minX, b.minX) + min(a.maxX, b.maxX)) / 2
                    let y = axis == "h" ? a.midY : (a.maxY + b.minY) / 2 + step
                    point(x, y).tap()
                    data("border", axis, context, one, two, Int(step), typed())
                }
            }
        }
        // The empty space left of ㄢ and beside ˊ / ˙ on the second page.
        guard let left = final["ㄢ"], let mark = final["ˊ"], let dot = final["˙"] else { data("gap", "missing", final.keys.sorted().joined(separator: "/")); return }
        for x in stride(from: left.minX - 40, through: left.minX + 4, by: 4) { clear(); prefix("ㄅ"); point(x, left.midY).tap(); data("gap", "left of ㄢ", Int(x - left.minX), typed()) }
        for x in stride(from: mark.minX - 28, through: mark.minX + 4, by: 4) { clear(); prefix("ㄅㄚ"); point(x, mark.midY).tap(); data("gap", "left of ˊ", Int(x - mark.minX), typed()) }
        for x in stride(from: dot.maxX - 4, through: dot.maxX + 28, by: 4) { clear(); prefix("ㄅㄚ"); point(x, dot.midY).tap(); data("gap", "right of ˙", Int(x - dot.maxX), typed()) }
    }

    /// First candidate for whole sentences.
    func testC_candidates() {
        let list = [
            "今天晚上要一起吃飯嗎": "ㄐㄧㄣ ㄊㄧㄢ ㄨㄢˇ ㄕㄤˋ ㄧㄠˋ ㄧˋ ㄑㄧˇ ㄔ ㄈㄢˋ ㄇㄚ˙", "我大概再十分鐘就到了": "ㄨㄛˇ ㄉㄚˋ ㄍㄞˋ ㄗㄞˋ ㄕˊ ㄈㄣ ㄓㄨㄥ ㄐㄧㄡˋ ㄉㄠˋ ㄌㄜ˙",
            "這個週末你有空嗎": "ㄓㄜˋ ㄍㄜ˙ ㄓㄡ ㄇㄛˋ ㄋㄧˇ ㄧㄡˇ ㄎㄨㄥˋ ㄇㄚ˙", "明天早上記得帶雨傘": "ㄇㄧㄥˊ ㄊㄧㄢ ㄗㄠˇ ㄕㄤˋ ㄐㄧˋ ㄉㄜ˙ ㄉㄞˋ ㄩˇ ㄙㄢˇ",
            "我已經把錢轉給你了": "ㄨㄛˇ ㄧˇ ㄐㄧㄥ ㄅㄚˇ ㄑㄧㄢˊ ㄓㄨㄢˇ ㄍㄟˇ ㄋㄧˇ ㄌㄜ˙", "最近天氣變冷要多穿一點": "ㄗㄨㄟˋ ㄐㄧㄣˋ ㄊㄧㄢ ㄑㄧˋ ㄅㄧㄢˋ ㄌㄥˇ ㄧㄠˋ ㄉㄨㄛ ㄔㄨㄢ ㄧˋ ㄉㄧㄢˇ",
            "可以幫我買一杯咖啡嗎": "ㄎㄜˇ ㄧˇ ㄅㄤ ㄨㄛˇ ㄇㄞˇ ㄧˋ ㄅㄟ ㄎㄚ ㄈㄟ ㄇㄚ˙", "下班以後再打電話給你": "ㄒㄧㄚˋ ㄅㄢ ㄧˇ ㄏㄡˋ ㄗㄞˋ ㄉㄚˇ ㄉㄧㄢˋ ㄏㄨㄚˋ ㄍㄟˇ ㄋㄧˇ"]
        for (want, reading) in list {
            clear()
            for syllable in reading.split(separator: " ") {
                var first = true
                for c in syllable {
                    let page = first ? initial : final, key = String(c)
                    guard let frame = page[key] ?? page.first(where: { $0.key.hasPrefix("三聲") })?.value else { data("candidate", "missing-key", want, key); break }
                    tap(frame); first = false
                }
                if let last = syllable.last, !"ˊˇˋ˙".contains(last) { tap(final[" "] ?? final[""] ?? app.keyboards.keys["space"].frame) } // first tone
            }
            let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); shot.name = "candidates-\(want)"; shot.lifetime = .keepAlways; add(shot)
            data("candidate", want, typed(), app.collectionViews.cells.allElementsBoundByIndex.prefix(5).map(\.label).joined(separator: "/"))
        }
    }
}
