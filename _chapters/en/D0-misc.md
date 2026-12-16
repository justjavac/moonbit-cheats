# Miscellaneous {#misc}

## Official resources {#links}

| Resource | URL |
|---|---|
| Website and downloads | [moonbitlang.com](https://www.moonbitlang.com) |
| Language docs | [docs.moonbitlang.com](https://docs.moonbitlang.com/en/latest/index.html) |
| Online playground | [tour.moonbitlang.com](https://tour.moonbitlang.com) |
| Standard library API | [mooncakes.io/docs/moonbitlang/core](https://mooncakes.io/docs/moonbitlang/core/) |
| Package registry | [mooncakes.io](https://mooncakes.io) |
| Blog and weekly | [moonbitlang.com/blog](https://www.moonbitlang.com/blog/) |
| Standard library source | [github.com/moonbitlang/core](https://github.com/moonbitlang/core) |
| Agent skills | [github.com/moonbitlang/skills](https://github.com/moonbitlang/skills) |

## About this page {#about}

| Item | Description |
|---|---|
| Content | A cheat sheet for MoonBit syntax, the standard library, the toolchain, and idioms. |
| Verification | Key code examples are compiled and verified with `moon check` / `moon test` in this repository's `examples/`. |
| Generator | Built with [Fus](https://github.com/justjavac/fus): `tools/prepare.mbtx` preprocesses the four locale sources under `_chapters/`, and Fus emits `/`, `/zh-tw/`, `/en/`, and `/ja/`. |
| Languages | Simplified Chinese, Traditional Chinese, English, Japanese — switch in the top bar. Anchors stay identical across locales. |
| Content license | CC BY-SA 4.0. |
| Code license | Apache-2.0. |
| Toolchain | `moonc 1.0.0-rc2`. |

## Printing and PDF {#print}

| Action | Description |
|---|---|
| Click the printer button in the top-right corner | Opens the browser print dialog (tooltip: "Print / export PDF"); on narrow screens it lives in the "More settings" panel. |
| Keyboard shortcut <kbd>P</kbd> | Same as above. |
| Choose "Save as PDF" as the destination | Produces a single-column A4 print version with interactive controls removed. |
| Print styles | Hide navigation, the search bar, and buttons automatically; keep a compact three-column contents block at the top; shrink the font size; avoid breaking table rows across pages. |

> **Tip** — The print version uses a single-column A4 layout, suitable for archiving and offline reading; for a two-column booklet, adjust the scale and margins in the print dialog.

## Contributing {#contributing}

| Method | Description |
|---|---|
| Report errors | Point out the section anchor + expected behavior + actual output. |
| Fix content | Edit the source for that locale (`_chapters/*.md` for Simplified Chinese, `_chapters/{zh-tw,en,ja}/` otherwise) and add a compilable example in `examples/`. |
| Add a section | Create `_chapters/NN-name.md` starting with `# Title {#anchor}`; it enters the table of contents automatically. Add the same file name to the other three locale directories. |
| Local preview | Run `./build.sh`, then open `public/index.html`. |
