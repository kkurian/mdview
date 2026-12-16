import AppKit
import WebKit

/// One open file. NSDocument provides recent files and tabs.
@objc(MarkdownDocument)
final class MarkdownDocument: NSDocument {
    override class var autosavesInPlace: Bool { false }
    override func read(from data: Data, ofType typeName: String) throws {}  // the view reads the file itself
    override func presentedItemDidChange() {}  // the view watches the file itself

    override func makeWindowControllers() {
        guard let fileURL else { return }
        let size = NSSize(width: 900, height: 1000)
        let window = NSWindow(contentRect: NSRect(origin: .zero, size: size),
                              styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.tabbingIdentifier = "mdview"
        window.contentViewController = ViewerController(file: fileURL)
        window.setContentSize(size)
        window.center()
        window.setFrameAutosaveName("mdview")
        addWindowController(NSWindowController(window: window))
    }
}

/// The document with a find bar above it, and the actions the menus call.
final class ViewerController: NSViewController, NSSearchFieldDelegate {
    private let file: URL
    private let page: MarkdownView
    private let search = NSSearchField()
    private let bar = NSStackView()
    private static let zoomKey = "zoom"

    init(file: URL) {
        self.file = file
        page = MarkdownView(file: file)
        super.init(nibName: nil, bundle: nil)
        let zoom = UserDefaults.standard.double(forKey: Self.zoomKey)
        page.pageZoom = zoom > 0 ? zoom : 1
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    override func loadView() {
        search.delegate = self
        search.placeholderString = "Find"
        bar.addArrangedSubview(search)
        bar.edgeInsets = NSEdgeInsets(top: 6, left: 10, bottom: 6, right: 10)
        bar.setHuggingPriority(.required, for: .vertical)
        bar.isHidden = true
        let stack = NSStackView(views: [bar, page])
        stack.orientation = .vertical
        stack.distribution = .fill
        stack.spacing = 0
        for v in [bar, page] { v.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true }
        view = stack
    }

    override func viewDidAppear() {
        super.viewDidAppear()
        view.window?.makeFirstResponder(page)
    }

    // MARK: Find

    @objc func showFind(_ sender: Any?) {
        bar.isHidden = false
        view.window?.makeFirstResponder(search)
    }
    @objc func findNext(_ sender: Any?) { find(backwards: false) }
    @objc func findPrevious(_ sender: Any?) { find(backwards: true) }

    private func find(backwards: Bool) {
        guard !search.stringValue.isEmpty else { return showFind(nil) }
        let options = WKFindConfiguration()
        options.backwards = backwards
        options.wraps = true
        page.find(search.stringValue, configuration: options) { if !$0.matchFound { NSSound.beep() } }
    }

    func control(_ control: NSControl, textView: NSTextView, doCommandBy command: Selector) -> Bool {
        switch command {
        case #selector(NSResponder.insertNewline(_:)):
            find(backwards: NSApp.currentEvent?.modifierFlags.contains(.shift) == true)
        case #selector(NSResponder.cancelOperation(_:)):
            bar.isHidden = true
            view.window?.makeFirstResponder(page)
        default: return false
        }
        return true
    }

    // MARK: Zoom and editing

    private func setZoom(_ zoom: CGFloat) {
        page.pageZoom = min(max(zoom, 0.5), 4)
        UserDefaults.standard.set(Double(page.pageZoom), forKey: Self.zoomKey)
    }
    @objc func zoomIn(_ sender: Any?) { setZoom(page.pageZoom * 1.1) }
    @objc func zoomOut(_ sender: Any?) { setZoom(page.pageZoom / 1.1) }
    @objc func actualSize(_ sender: Any?) { setZoom(1) }
    @objc func editFile(_ sender: Any?) { openInEditor(file) }
}

/// Opens a file in Sublime Text, or in TextEdit when Sublime isn't installed.
func openInEditor(_ url: URL) {
    let ids = ["com.sublimetext.4", "com.sublimetext.3", "com.apple.TextEdit"]
    guard let editor = ids.lazy.compactMap({ NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0) }).first else { return }
    NSWorkspace.shared.open([url], withApplicationAt: editor, configuration: NSWorkspace.OpenConfiguration())
}
