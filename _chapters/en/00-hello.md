# Hello, MoonBit {#hello}

MoonBit is an end-to-end language toolchain for cloud and edge computing that compiles to four backends: **Wasm**, **Wasm GC**, **JavaScript**, and **Native**. It packs algebraic data types, pattern matching, traits, checked error handling, and async into a compact syntax, and ships with its own build system, package manager, testing, and documentation tools.

This page is a **single-page cheat sheet**: it lists syntax and standard library usage by topic, aimed at people who already program and need a quick lookup. The syntax follows `moonc 1.0.0-rc1`, and key examples are verified by local compilation.

## Thirty-second start {#quickstart}

```moonbit
fn main {
  println("Hello, MoonBit!")
}
```

```bash
# Linux / macOS
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash

# Windows (PowerShell)
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser; irm https://cli.moonbitlang.com/install/powershell.ps1 | iex
```

```bash
moon new hello      # Create a module
cd hello
moon run cmd/main   # Run
moon test           # Run tests
```

Try it online: {{T}} · Download and IDE setup: {{M /download/}}

## Language features {#features}

- **Expression-oriented**: `if`, `match`, and loops all return values; the last expression in a function body is the return value.
- **Reference semantics by default**: arrays, Maps, and structs with `mut` fields are passed by reference; primitive types become mutable explicitly via `Ref[T]`.
- **No lifetime annotations**: there is a GC and no ownership system, so the learning curve is gentler than Rust.
- **Checked errors**: functions declare possible errors with `raise E`, and the compiler forces callers to handle or propagate them.
- **Multiple backends**: a single module can mix native and wasm/js packages that share a domain model.
- **Fast compilation, small output**: official benchmarks emphasize compile speed and Wasm artifact size.

## Legend {#legend}

| Symbol | Meaning |
|---|---|
| {{L language/index.html}} | Links to the **language reference** (docs.moonbitlang.com) |
| {{T}} | Links to the **online playground** (tour.moonbitlang.com) |
| {{A builtin/}} | Links to the **standard library API** (mooncakes.io) |
| {{P moonbitlang/x}} | Links to the **mooncakes package** page |
| {{G index.html}} | Links to a **tutorial** |
| {{D index.html}} | Links to the **toolchain docs** |
| {{M}} | Links to the **MoonBit website** |
| {{bad}} | **Bad example** or common pitfall |
| {{dep}} | **Deprecated**; do not use in new code |
| {{exp}} | **Experimental** feature; may change |
| {{hot}} | **Recommended** usage |
| {{note 1}} | Footnote |

## Conventions {#conventions}

- `...` in code blocks denotes omitted implementation details.
- `T?` is shorthand for `Option[T]`; `T` can be any type.
- Items marked {{exp}} may change between versions; after upgrading the toolchain, rely on `moon check`.
- Type names default to `UpperCamel`, values and functions to `lower_snake`, and enum constructors must start uppercase.
