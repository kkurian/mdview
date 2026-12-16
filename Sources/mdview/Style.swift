import Foundation

/// The stylesheet in use: the user's copy, created from the built-in one the first time.
enum Style {
    static let url = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".config/mdview/style.css")
    static let builtIn = Bundle.main.resourceURL!.appendingPathComponent("style.css")

    static func createIfMissing() {
        let files = FileManager.default
        guard !files.fileExists(atPath: url.path) else { return }
        try? files.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? files.copyItem(at: builtIn, to: url)
    }

    static func read() -> String {
        (try? String(contentsOf: url, encoding: .utf8)) ?? (try? String(contentsOf: builtIn, encoding: .utf8)) ?? ""
    }
}

/// Calls `changed` when a file's contents may have changed. It looks at the path, not an open file, so it keeps
/// working with editors that save by replacing the file.
final class FileWatcher {
    private var timer: Timer?
    private var last: Stamp?

    private struct Stamp: Equatable { var modified: Date?; var size: Int?; var inode: Int? }

    init(_ url: URL, changed: @escaping () -> Void) {
        last = Self.stamp(url)
        timer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { [weak self] _ in
            let now = Self.stamp(url)
            guard let self, now != self.last else { return }
            self.last = now
            changed()
        }
        timer?.tolerance = 0.1
    }

    deinit { timer?.invalidate() }

    private static func stamp(_ url: URL) -> Stamp? {
        guard let a = try? FileManager.default.attributesOfItem(atPath: url.resolvingSymlinksInPath().path) else { return nil }
        return Stamp(modified: a[.modificationDate] as? Date, size: a[.size] as? Int, inode: a[.systemFileNumber] as? Int)
    }
}
