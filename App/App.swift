import SwiftUI
import UIKit

@main struct ProbeApp: App {
    var body: some Scene { WindowGroup { Editor().padding(.top, 20) } }
}
struct Editor: UIViewRepresentable {
    func makeUIView(context: Context) -> UITextView {
        let v = UITextView()
        v.font = .systemFont(ofSize: 24)
        v.accessibilityIdentifier = "editor"
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { v.becomeFirstResponder() }
        return v
    }
    func updateUIView(_ v: UITextView, context: Context) {}
}
