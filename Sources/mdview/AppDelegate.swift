import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let recent = NSMenu(title: "Open Recent")

    func applicationWillFinishLaunching(_ notification: Notification) { Style.createIfMissing() }
    func applicationDidFinishLaunching(_ notification: Notification) { NSApp.activate(ignoringOtherApps: true) }
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool { true }

    /// Started, or clicked in the Dock, with nothing open: ask for a file.
    func applicationOpenUntitledFile(_ sender: NSApplication) -> Bool {
        NSDocumentController.shared.openDocument(nil)
        return true
    }

    @objc func editStyle(_ sender: Any?) {
        Style.createIfMissing()
        openInEditor(Style.url)
    }

    // MARK: Menus

    func makeMenu() -> NSMenu {
        let main = NSMenu()
        @discardableResult
        func add(_ title: String, _ items: [NSMenuItem]) -> NSMenu {
            let menu = NSMenu(title: title)
            items.forEach(menu.addItem)
            let holder = NSMenuItem()
            holder.submenu = menu
            main.addItem(holder)
            return menu
        }
        func item(_ title: String, _ action: Selector?, _ key: String = "", _ flags: NSEvent.ModifierFlags = .command) -> NSMenuItem {
            let i = NSMenuItem(title: title, action: action, keyEquivalent: key)
            i.keyEquivalentModifierMask = flags
            return i
        }
        let style = item("Edit Stylesheet…", #selector(editStyle), ",")
        style.target = self
        let recentItem = item("Open Recent", nil)
        recent.delegate = self
        recentItem.submenu = recent

        add("mdview", [
            item("About mdview", #selector(NSApplication.orderFrontStandardAboutPanel(_:))), .separator(),
            style, .separator(),
            item("Hide mdview", #selector(NSApplication.hide(_:)), "h"),
            item("Quit mdview", #selector(NSApplication.terminate(_:)), "q")])
        add("File", [
            item("Open…", #selector(NSDocumentController.openDocument(_:)), "o"), recentItem, .separator(),
            item("Edit in Sublime Text", #selector(ViewerController.editFile(_:)), "e"), .separator(),
            item("Close", #selector(NSWindow.performClose(_:)), "w")])
        add("Edit", [
            item("Copy", #selector(NSText.copy(_:)), "c"),
            item("Paste", #selector(NSText.paste(_:)), "v"),
            item("Select All", #selector(NSText.selectAll(_:)), "a"), .separator(),
            item("Find…", #selector(ViewerController.showFind(_:)), "f"),
            item("Find Next", #selector(ViewerController.findNext(_:)), "g"),
            item("Find Previous", #selector(ViewerController.findPrevious(_:)), "g", [.command, .shift])])
        add("View", [
            item("Zoom In", #selector(ViewerController.zoomIn(_:)), "="),
            item("Zoom Out", #selector(ViewerController.zoomOut(_:)), "-"),
            item("Actual Size", #selector(ViewerController.actualSize(_:)), "0"), .separator(),
            item("Enter Full Screen", #selector(NSWindow.toggleFullScreen(_:)), "f", [.command, .control])])
        NSApp.windowsMenu = add("Window", [
            item("Minimize", #selector(NSWindow.performMiniaturize(_:)), "m"),
            item("Zoom", #selector(NSWindow.performZoom(_:)))])
        return main
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        for url in NSDocumentController.shared.recentDocumentURLs {
            let i = NSMenuItem(title: url.lastPathComponent, action: #selector(openRecent(_:)), keyEquivalent: "")
            i.toolTip = url.path
            i.representedObject = url
            i.target = self
            menu.addItem(i)
        }
    }

    @objc private func openRecent(_ sender: NSMenuItem) {
        if let url = sender.representedObject as? URL { openDocuments([url]) }
    }
}
