import AppKit

// `mdview --snapshot in.md out.png [--dark] [--wait SECONDS]` draws a document to an image without opening a
// window. Anything else starts the app.
let arguments = CommandLine.arguments
let app = NSApplication.shared
if arguments.count >= 4, arguments[1] == "--snapshot" {
    Snapshot.run(Array(arguments.dropFirst(2)))
} else {
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.regular)
    app.mainMenu = delegate.makeMenu()
    app.run()
}
