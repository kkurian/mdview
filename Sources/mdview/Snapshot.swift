import AppKit
import WebKit

/// Draws a document to a PNG with no window on screen, to check a change to the code or the stylesheet.
enum Snapshot {
    static func run(_ args: [String]) -> Never {
        let file = URL(fileURLWithPath: args[0]), out = URL(fileURLWithPath: args[1])
        let wait = args.firstIndex(of: "--wait").flatMap { $0 + 1 < args.count ? Double(args[$0 + 1]) : nil } ?? 0.5
        guard FileManager.default.isReadableFile(atPath: file.path) else { fail("cannot read \(file.path)") }
        NSApp.setActivationPolicy(.prohibited)
        NSApp.appearance = NSAppearance(named: args.contains("--dark") ? .darkAqua : .aqua)
        var view: MarkdownView!
        view = MarkdownView(file: file) {
            DispatchQueue.main.asyncAfter(deadline: .now() + wait) {
                view.evaluateJavaScript("document.getElementById('content').offsetHeight") { height, _ in
                    view.frame.size.height = min(max(height as? CGFloat ?? 1000, 400), 8000)
                    view.takeSnapshot(with: nil) { image, error in
                        guard let tiff = image?.tiffRepresentation,
                              let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]),
                              (try? png.write(to: out)) != nil
                        else { fail("snapshot failed: \(error.map { "\($0)" } ?? "could not write the image")") }
                        exit(0)
                    }
                }
            }
        }
        // Not NSApp.run(): that would also try to open the file names on the command line as documents.
        while true { RunLoop.main.run(mode: .default, before: .distantFuture) }
    }

    private static func fail(_ message: String) -> Never {
        FileHandle.standardError.write(Data("mdview: \(message)\n".utf8))
        exit(1)
    }
}
