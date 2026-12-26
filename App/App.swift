import SwiftUI
import UIKit

@main struct ProbeApp: App {
    var body: some Scene {
        WindowGroup {
            if ProcessInfo.processInfo.arguments.contains("-calibrate") {
                TouchPad()
            } else {
                Editor().padding(.top, 20)
            }
        }
    }
}

/// Plain view used only to time the same press-and-drag calls MeasureTests uses.
/// Logs touch phase, event timestamp, and position. Not used while measuring the keyboard.
struct TouchPad: UIViewRepresentable {
    final class Pad: UIView {
        let log = UITextView()
        override init(frame: CGRect) {
            super.init(frame: frame)
            backgroundColor = .white
            isMultipleTouchEnabled = false
            accessibilityIdentifier = "touchpad"
            log.isEditable = false
            log.isUserInteractionEnabled = false
            log.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
            log.accessibilityIdentifier = "touchlog"
            log.text = ""
            addSubview(log)
        }
        required init?(coder: NSCoder) { fatalError() }
        override func layoutSubviews() { log.frame = CGRect(x: 8, y: 60, width: bounds.width - 16, height: 280) }
        func record(_ phase: String, _ touches: Set<UITouch>) {
            guard let t = touches.first else { return }
            let p = t.location(in: nil)
            let line = String(format: "TOUCH|%@|%.4f|%.2f|%.2f", phase, t.timestamp, p.x, p.y)
            log.text = (log.text ?? "") + line + "\n"
            print(line)
        }
        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { record("down", touches) }
        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { record("move", touches) }
        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { record("up", touches) }
        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { record("cancel", touches) }
    }
    func makeUIView(context: Context) -> Pad { Pad() }
    func updateUIView(_ v: Pad, context: Context) {}
}
struct Editor: UIViewRepresentable {
    final class Box: UIView {
        let text = UITextView()
        let clear = UIButton(type: .system)
        override init(frame: CGRect) {
            super.init(frame: frame)
            text.font = .systemFont(ofSize: 24)
            text.accessibilityIdentifier = "editor"
            clear.setTitle("clear", for: .normal)
            clear.accessibilityIdentifier = "clear"
            // Resets both the text and the half-typed syllable, so every measurement starts the same way.
            clear.addAction(UIAction { [weak self] _ in
                guard let text = self?.text else { return }
                text.unmarkText(); text.text = ""; text.resignFirstResponder(); text.becomeFirstResponder()
            }, for: .touchUpInside)
            addSubview(text); addSubview(clear)
        }
        required init?(coder: NSCoder) { fatalError() }
        override func layoutSubviews() {
            clear.frame = CGRect(x: 0, y: 0, width: 100, height: 44)
            text.frame = CGRect(x: 0, y: 50, width: bounds.width, height: 200)
        }
    }
    func makeUIView(context: Context) -> Box {
        let v = Box()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { v.text.becomeFirstResponder() }
        return v
    }
    func updateUIView(_ v: Box, context: Context) {}
}
