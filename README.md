# mdview

**A read-only Markdown viewer for Mac whose whole look is one CSS file.**

For people who read a lot of Markdown and want every file to look exactly the way they like. If you want to write Markdown, use an editor: mdview never changes your documents.

<img src="docs/screenshot.png" width="600" alt="An mdview window with a dark Solarized stylesheet and a fixed-width font, showing headings, links, a quotation, lists and checkboxes">

*This is mdview with a customized stylesheet: Source Code Pro and dark Solarized colors. It starts out plainer, in the system font, and follows your Mac's light or dark mode.*

- **One stylesheet for everything.** Save it, and every open window updates.
- **Live documents.** When a file changes on disk, its window updates.
- **Draws what you'd expect.** Tables, task lists, footnotes, highlighted code, and local images, including ones with separate light and dark versions.
- **No scripts.** Scripts inside a document don't run.
- **Works offline.** The only things it fetches are images and video that a document links to on the web.

## Install

You need macOS 13 or later and Xcode.

```sh
./build.sh --install
```

This puts the app in `~/Applications` and the `mdview` command in `~/.local/bin`.

To open every `.md` file in mdview, select one in Finder, press ⌘I, choose mdview under **Open with**, and click **Change All**.

## Use

```sh
mdview notes.md
```

You can also double-click a file once mdview is your default, or drop one on an open window.

| Keys | Action |
|---|---|
| ⌘O | Open a file |
| ⌘F, ⌘G, ⇧⌘G | Find, next, previous |
| ⌘=, ⌘-, ⌘0 | Zoom in, zoom out, actual size |
| ⌘, | Edit the stylesheet |

## Make it yours

Press ⌘, to open `~/.config/mdview/style.css`. The settings you're most likely to change are at the top:

```css
--font: "New York", ui-serif, Georgia;
--size: 20px;
--line-height: 1.7;
--width: 40rem;
```

The rest is ordinary CSS, and you can change that too. To get the original back, delete the file and open mdview again.

To change what the app does, start with one of these files, then run `./build.sh --install` again:

| File | What it does |
|---|---|
| `Resources/page.js` | Turns Markdown into the page |
| `Sources/mdview/MarkdownView.swift` | Draws the page, follows links, accepts dropped files |
| `Sources/mdview/Document.swift` | The window, find bar and zoom |
| `Sources/mdview/AppDelegate.swift` | The menus |

To check a change without opening a window, draw a document to an image:

```sh
mdview --snapshot example/example.md out.png --dark
```

## Why

Because I don't need an IDE but goddamn is there a lot of markdown these days.

## License

[MIT](LICENSE), by Kerry Ivan Kurian. Built on [markdown-it](https://github.com/markdown-it/markdown-it) and [highlight.js](https://highlightjs.org). The licenses of the bundled libraries are in `Resources/vendor/LICENSES.txt`.
