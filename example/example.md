---
title: Example
---
# Everything mdview can draw

Plain text with **bold**, *italic*, ~~struck out~~, `inline code`, a [web link](https://example.com), a [link to another file](../README.md) and a [link down the page](#code). Here is a footnote.[^1]

> A quotation, set apart from the text around it.

## Lists

- First
- Second
  - Nested

1. One
2. Two

- [x] Done
- [ ] Not done

## Table

| Setting | Default | What it does |
|---|---|---|
| `--size` | 18px | Size of the body text |
| `--width` | 44rem | Width of the column |

## Code

```swift
// Comments, keywords, strings and numbers
func greet(_ name: String) -> String {
    let times = 3
    return "Hello, \(name)" + String(repeating: "!", count: times)
}
```

```
No language named, so no colors: <b>not bold</b>
```

## Images

![A local image](image.svg)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="image.svg">
  <img src="image.svg" alt="The same image, offered in light and dark versions">
</picture>

Scripts inside a document are ignored, so this line should be the last thing before the footnote.

<script>document.body.innerHTML = "A SCRIPT RAN"</script>
<img src="missing.png" alt="" onerror="document.body.innerHTML = 'A HANDLER RAN'">

[^1]: Footnotes collect at the bottom.
