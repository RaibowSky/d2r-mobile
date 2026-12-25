import SwiftUI
import UIKit

@main struct ProbeApp: App {
    var body: some Scene { WindowGroup { Editor().padding(.top, 20) } }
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
