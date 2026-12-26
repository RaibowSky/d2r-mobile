import XCTest

/// Second round: Delete, suggestions after a word, toneless typing, and more sentences.
/// Every result is one line, `DATA|` followed by a JSON object. Reuses the helpers in MeasureTests.
final class SecondRoundTests: XCTestCase {
    private let kit = MeasureTests()
    private var app: XCUIApplication { kit.app }
    private var editor: XCUIElement { kit.editor }
    /// Space-bar frame taken once on the second page during setUp. First tone taps this centre.
    private var spaceFrame = CGRect.zero

    override func setUp() {
        continueAfterFailure = true
        kit.setUp()
        spaceFrame = kit.final[" "] ?? kit.final[""] ?? .zero
    }

    private func out(_ values: [String: Any]) {
        let json = try! JSONSerialization.data(withJSONObject: values, options: [.sortedKeys])
        print("DATA|" + String(data: json, encoding: .utf8)!)
    }
    /// Candidate or suggestion bar, best first. A label is "word, description of each character".
    private func bar(_ count: Int = 9) -> [String] {
        app.collectionViews.cells.allElementsBoundByIndex.prefix(count).map { $0.label.components(separatedBy: ",")[0] }
    }
    private func text() -> String { editor.value as? String ?? "" }
    private func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = name; a.lifetime = .keepAlways; add(a)
    }
    private var deleteKey: XCUIElement {
        for name in ["delete", "Delete", "刪除"] {
            for e in [app.keyboards.keys[name], app.keyboards.buttons[name]] where e.exists { return e }
        }
        return app.keyboards.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] 'delete'")).firstMatch
    }
    /// Fully toned reading, centred taps.
    private func type(_ reading: String) {
        for syllable in reading.split(separator: " ") {
            var page = kit.initial
            for c in syllable { if let f = page[String(c)] { kit.tap(f) } else { out(["test": "missing-key", "key": String(c), "reading": reading]) }; page = kit.final }
            if let last = syllable.last, !"ˊˇˋ˙".contains(last) {
                if spaceFrame.width > 1 { kit.tap(spaceFrame) } else { out(["test": "missing-key", "key": "space", "reading": reading]) }
            }
        }
    }
    /// Chooses `word` from the bar. False when it is not on screen.
    private func choose(_ word: String) -> Bool {
        let cell = app.collectionViews.cells.matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", word, word + ",")).firstMatch
        guard cell.waitForExistence(timeout: 2) else { return false }
        cell.tap(); usleep(500_000); return true
    }
    private let words: [(String, String)] = [
        ("今天", "ㄐㄧㄣ ㄊㄧㄢ"), ("我們", "ㄨㄛˇ ㄇㄣ˙"), ("你好嗎", "ㄋㄧˇ ㄏㄠˇ ㄇㄚ˙"), ("覺得", "ㄐㄩㄝˊ ㄉㄜ˙")]

    /// Does the first Delete after choosing a word remove a character, or only the suggestions?
    func testD1_deleteAfterWord() {
        for (word, reading) in words {
            kit.clear(); type(reading)
            guard choose(word) else { out(["test": "deleteAfterWord", "word": word, "error": "not offered", "bar": bar()]); continue }
            var steps: [[String: Any]] = [["text": text(), "bar": bar()]]
            shot("after-\(word)")
            for i in 1...3 {
                deleteKey.tap(); usleep(400_000)
                steps.append(["text": text(), "bar": bar()])
                if i == 1 { shot("after-\(word)-delete1") }
            }
            out(["test": "deleteAfterWord", "word": word, "steps": steps])
        }
    }

    /// What one Delete removes while Zhuyin is still being typed, with committed text in front.
    func testD2_deleteWhileComposing() {
        for reading in ["ㄐㄧㄣ ㄊㄧㄢ", "ㄨㄢˇ ㄕㄤˋ", "ㄒㄩㄝˊ"] {
            for committed in [false, true] {
                kit.clear()
                if committed { type("ㄨㄛˇ"); _ = choose("我") }
                type(reading)
                var steps = [text()]
                for _ in 0..<12 { deleteKey.tap(); usleep(300_000); steps.append(text()); if text().isEmpty { break } }
                out(["test": "deleteWhileComposing", "reading": reading, "committedFirst": committed, "steps": steps])
            }
        }
    }

    /// Holds Delete. The app logs the time and the remaining length at every change.
    func testD3_holdDelete() {
        for sample in ["plain", "punctuated", "english"] {
            for seconds in [0.7, 2, 5] as [Double] {
                app.buttons["fill-\(sample)"].tap(); usleep(700_000)
                let before = text()
                deleteKey.press(forDuration: seconds); usleep(500_000)
                out(["test": "holdDelete", "sample": sample, "seconds": seconds, "before": before.count, "left": text().count,
                     "log": app.staticTexts["changes"].label])
            }
        }
    }

    /// Suggestions shown right after a word is chosen.
    func testE_suggestions() {
        let more: [(String, String)] = words + [
            ("我", "ㄨㄛˇ"), ("你", "ㄋㄧˇ"), ("可以", "ㄎㄜˇ ㄧˇ"), ("謝謝", "ㄒㄧㄝˋ ㄒㄧㄝˋ"), ("明天", "ㄇㄧㄥˊ ㄊㄧㄢ"), ("好", "ㄏㄠˇ"),
            ("是", "ㄕˋ"), ("在", "ㄗㄞˋ"), ("不", "ㄅㄨˋ"), ("想", "ㄒㄧㄤˇ"), ("吃", "ㄔ"), ("知道", "ㄓ ㄉㄠˋ"), ("為什麼", "ㄨㄟˋ ㄕㄣˊ ㄇㄜ˙"),
            ("因為", "ㄧㄣ ㄨㄟˋ"), ("喜歡", "ㄒㄧˇ ㄏㄨㄢ"), ("台灣", "ㄊㄞˊ ㄨㄢ")]
        for (word, reading) in more {
            kit.clear(); type(reading)
            let offered = bar()
            let chosen = choose(word)
            out(["test": "suggestions", "word": word, "candidates": offered, "chosen": chosen, "text": text(), "bar": chosen ? bar(12) : []])
        }
    }

    /// Tones left out, and only the first symbol of each syllable. Switches page with Shift when a key is not on screen.
    func testF_withoutTones() {
        let list: [(String, String, String)] = [
            ("今天晚上", "ㄐㄧㄣㄊㄧㄢㄨㄢㄕㄤ", "no tones"), ("今天晚上", "ㄐㄊㄨㄕ", "first symbols"), ("什麼時候", "ㄕㄇㄕㄏ", "first symbols"),
            ("我知道了", "ㄨㄓㄉㄌ", "first symbols"), ("沒有關係", "ㄇㄧㄍㄒ", "first symbols"), ("什麼時候", "ㄕㄣㄇㄜㄕㄏㄡ", "no tones"),
            ("我知道了", "ㄨㄛㄓㄉㄠㄌㄜ", "no tones"), ("吃飯了嗎", "ㄔㄈㄢㄌㄜㄇㄚ", "no tones")]
        for (want, symbols, kind) in list {
            kit.clear(); var problem = ""
            for c in symbols {
                let key = app.keyboards.keys[String(c)]
                if !key.exists || !key.isHittable {
                    let shift = app.keyboards.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] 'shift' OR identifier CONTAINS[c] 'shift'")).firstMatch
                    if shift.exists { shift.tap(); usleep(300_000) }
                }
                if key.exists { key.tap() } else { problem += "missing \(c) " }
            }
            out(["test": "withoutTones", "want": want, "symbols": symbols, "kind": kind, "text": text(), "bar": bar(), "problem": problem])
            shot("toneless-\(symbols)")
        }
    }

    /// First candidates for whole sentences typed with every tone. Two halves, so one can be repeated alone.
    func testG1_sentences() { run(sentences.prefix(sentences.count / 2)) }
    func testG2_sentences() { run(sentences.dropFirst(sentences.count / 2)) }
    private func run(_ list: ArraySlice<(String, String, String)>) {
        for (source, want, reading) in list {
            kit.clear(); type(reading)
            let offered = bar()
            out(["test": "sentence", "source": source, "want": want, "right": offered.first == want, "typed": text(), "bar": offered])
        }
    }
}
