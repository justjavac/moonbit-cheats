# moonbit-cheats

A dense, single-page **MoonBit language cheat sheet** — syntax, standard library, error handling, async, FFI and toolchain, in one printable page.

**Read it online → <https://justjavac.github.io/moonbit-cheats/>**

[简体中文](https://justjavac.github.io/moonbit-cheats/) · [繁體中文](https://justjavac.github.io/moonbit-cheats/zh-tw/) · [English](https://justjavac.github.io/moonbit-cheats/en/) · [日本語](https://justjavac.github.io/moonbit-cheats/ja/)

## What's inside

17 chapters, ~690 lookup entries, 41 code samples:

- data structures, functions, control flow, pattern matching
- generics and traits, error handling, strings, collections, numbers
- JSON, async, FFI and backends, toolchain, idioms

Every key example is compiled with `moonc 1.0.0-rc1` in `examples/`.

## Features

- One page, high information density, print / PDF friendly
- Light and dark themes, five font sizes, keyboard shortcuts (`/`, `D`, `P`)
- Four languages with identical anchors
- No tracking, no external assets — CSS, JS and the logo are inlined

## Build locally

```bash
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash
moon install justjavac/fus/fus

./build.sh            # generate public/
python3 -m http.server 8000 --directory public
```

Then open <http://127.0.0.1:8000/>.

## Structure

```text
_chapters/          # source, Simplified Chinese (en/, zh-tw/, ja/)
tools/prepare.mbtx  # preprocessor: macros, anchors, TOC, UI strings
_layouts/           # one Jinja layout for all locales
_includes/          # inlined CSS / JS / logo
examples/           # compiled samples verified by moon test
```

## Contributing

Edit the matching file under `_chapters/<lang>/`, keep code blocks and `{#anchor}` ids in sync across locales, run `moon test && ./build.sh`, then open a PR.

## License

Content [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), code Apache-2.0. MoonBit name and logo belong to the MoonBit team. Inspired by [cheats.rs](https://github.com/ralfbiedert/cheats.rs).
