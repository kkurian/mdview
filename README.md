# mdview

**A Markdown viewer for Mac whose whole look is one CSS file.**

For people who read a lot of Markdown and want it to look exactly the way they like. It is a viewer, not an editor: ⌘E hands the file to Sublime Text.

- Change `~/.config/mdview/style.css` and every open window updates when you save
- Open documents update when their files change
- Tables, task lists, footnotes, highlighted code, local images, light and dark mode
- Works offline, and never runs scripts found in a document

## Install

Needs macOS 13 or later and Xcode.

```sh
./build.sh --install
```

This puts the app in `~/Applications` and the `mdview` command in `~/.local/bin`.

## Use

```sh
mdview notes.md
```

You can also drop a file on an open window, or choose **Open With** in Finder.

| Keys | Action |
|---|---|
| ⌘, | Edit the stylesheet |
| ⌘E | Edit the document |
| ⌘F, ⌘G, ⇧⌘G | Find, next, previous |
| ⌘=, ⌘-, ⌘0 | Zoom in, zoom out, actual size |

## Customize

Start with the settings at the top of the stylesheet: fonts, text size, line height, column width and colors. Everything below them is ordinary CSS, and you can change that too. To get the original back, delete your copy and open mdview again.

To change what the app does rather than how it looks:

- `Resources/page.js` turns Markdown into the page
- `Sources/mdview/Document.swift` has the window, find bar and zoom
- `Sources/mdview/AppDelegate.swift` has the menus

To check a change without opening a window:

```sh
mdview --snapshot example/example.md out.png --dark
```

## Credits

By Kerry Ivan Kurian. Built on [markdown-it](https://github.com/markdown-it/markdown-it) and [highlight.js](https://highlightjs.org); their licenses are in `Resources/vendor/LICENSES.txt`.
