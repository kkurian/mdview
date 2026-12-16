import AppKit
import UniformTypeIdentifiers
import WebKit

let markdownExtensions: Set<String> = ["md", "markdown", "mdown", "mkd"]

/// Shows one Markdown file, and redraws when the file or the stylesheet changes.
final class MarkdownView: WKWebView, WKNavigationDelegate, WKScriptMessageHandler {
    private let file: URL
    private var watchers: [FileWatcher] = []
    private var ready: (() -> Void)?

    init(file: URL, ready: (() -> Void)? = nil) {
        self.file = file
        self.ready = ready
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(AppFiles(), forURLScheme: "mdview")
        config.websiteDataStore = .nonPersistent()
        super.init(frame: NSRect(x: 0, y: 0, width: 900, height: 1000), configuration: config)
        config.userContentController.add(WeakHandler(self), name: "link")
        navigationDelegate = self
        allowsMagnification = true
        setValue(false, forKey: "drawsBackground")  // no white flash in dark mode
        load(URLRequest(url: URL(string: "mdview://app/page.html")!))
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    // MARK: Drawing

    func showStyle() {
        callAsyncJavaScript("setStyle(css)", arguments: ["css": Style.read()], in: nil, in: .page)
    }

    func showText(then done: (() -> Void)? = nil) {
        // While an editor replaces the file it can be missing for a moment: keep showing the old text.
        guard let data = try? Data(contentsOf: file) else { done?(); return }
        let text = String(decoding: data, as: UTF8.self)
        let folder = file.deletingLastPathComponent().path
        callAsyncJavaScript("render(text, folder)", arguments: ["text": text, "folder": folder], in: nil, in: .page) { result in
            if case .failure(let error) = result { NSLog("mdview: could not draw the page: \(error)") }
            done?()
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        showStyle()
        showText { [weak self] in self?.ready?(); self?.ready = nil }
        watchers = [FileWatcher(file) { [weak self] in self?.showText() },
                    FileWatcher(Style.url) { [weak self] in self?.showStyle() }]
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        load(URLRequest(url: URL(string: "mdview://app/page.html")!))
    }

    // MARK: Links

    /// The page itself is the only thing this view ever loads. Clicked links arrive through the message below.
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        decisionHandler(action.request.url?.absoluteString == "mdview://app/page.html" ? .allow : .cancel)
    }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let href = message.body as? String, let url = URL(string: href, relativeTo: file)?.absoluteURL else { return }
        if url.isFileURL {
            let target = URL(fileURLWithPath: url.path)
            if markdownExtensions.contains(target.pathExtension.lowercased()) {
                openDocuments([target])
            } else if FileManager.default.fileExists(atPath: target.path) {
                // Shown in Finder, not opened: a document should not be able to start a program.
                NSWorkspace.shared.activateFileViewerSelecting([target])
            } else {
                NSSound.beep()
            }
        } else if ["http", "https", "mailto"].contains(url.scheme?.lowercased() ?? "") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: Drag and drop

    private func droppedFiles(_ info: NSDraggingInfo) -> [URL] {
        let options: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
        return info.draggingPasteboard.readObjects(forClasses: [NSURL.self], options: options) as? [URL] ?? []
    }
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation { droppedFiles(sender).isEmpty ? [] : .copy }
    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation { draggingEntered(sender) }
    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool { true }
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        openDocuments(droppedFiles(sender))
        return true
    }
}

func openDocuments(_ urls: [URL]) {
    for url in urls {
        NSDocumentController.shared.openDocument(withContentsOf: url, display: true) { _, _, error in
            if let error { NSApp.presentError(error) }
        }
    }
}

/// WebKit keeps its message handlers alive; this stops it from keeping the whole view alive too.
private final class WeakHandler: NSObject, WKScriptMessageHandler {
    weak var target: WKScriptMessageHandler?
    init(_ target: WKScriptMessageHandler) { self.target = target }
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        target?.userContentController(controller, didReceive: message)
    }
}

/// Serves mdview://app/… from the app's resources, and mdview://file/… for images and video on disk.
private final class AppFiles: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url else { return }
        let type = UTType(filenameExtension: url.pathExtension)
        var data: Data?
        if url.host == "app" {
            data = try? Data(contentsOf: Bundle.main.resourceURL!.appendingPathComponent(url.path))
        } else if url.host == "file", let type, type.conforms(to: .image) || type.conforms(to: .movie) {
            data = try? Data(contentsOf: URL(fileURLWithPath: url.path))
        }
        guard let data else { return task.didFailWithError(URLError(.fileDoesNotExist)) }
        task.didReceive(URLResponse(url: url, mimeType: type?.preferredMIMEType ?? "application/octet-stream",
                                    expectedContentLength: data.count, textEncodingName: "utf-8"))
        task.didReceive(data)
        task.didFinish()
    }
    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}
