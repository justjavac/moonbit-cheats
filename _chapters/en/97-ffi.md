# FFI and backends {#ffi}

The same MoonBit code can compile to four backends; FFI declarations are per-backend and isolated by conditional compilation.

## External functions {#extern}

| Example | Description |
|---|---|
| `extern "C" fn f(x : Int) -> Int = "sym"` | Native backend: link the C symbol `sym`. |
| `extern "js" fn f() -> Double = "() => Date.now()"` | JS backend: the body is written directly in JavaScript. |
| `extern "wasm" fn f() -> Int = "env" "f"` | Wasm backend: import function `f` from module `env`; inline functions are written `#|(func ...)` and have no function name. |
| `#external type Handle` | External opaque type: `externref` for wasm, `any` for js, `void*` for native. |
| `#borrow(params..)` / `#owned(params..)` | Ownership annotations for C FFI pointer parameters; `params` is a subset of parameter names and must appear before the `extern` declaration. |
| `#export_name("name")` | Export symbol name; only valid for packages with `pkgtype(kind: "foreign_library")`. |

```moonbit
extern "js" fn now_ms() -> Double = "() => Date.now()"

test "js ffi" {
  inspect(now_ms() > 0.0, content="true")
}
```

## Backends {#backends}

| Target | Output | Typical use |
|---|---|---|
| `wasm` | `.wasm` linear-memory module | Browsers, edge functions, plugins. |
| `wasm-gc` | Module using Wasm GC | Smaller artifacts that cooperate directly with the host GC. |
| `js` | JavaScript (ESM / CJS / IIFE) | Node.js, front-end integration. |
| `native` | Native executable | CLIs, servers. |
| `llvm` | Native code via LLVM | Scenarios that need LLVM optimizations. |

| Command | Description |
|---|---|
| `moon build --target js` | Build for a specific backend. |
| `moon check --target all` | Type-check all backends. |
| `moon run --target js cmd/main` | Run with a specific backend. |
| `moon test --target wasm-gc` | Run tests on a specific backend. |

## Conditional compilation {#cfg}

| Form | Description |
|---|---|
| `#cfg(target="js")` | Compile the declaration only for the JS backend. |
| `#cfg(platform="windows")` | Compile only in Windows native builds. |
| `#cfg(not(target="js"))` | Negation. |
| `#cfg(all(target="native", platform="linux"))` | Satisfy multiple conditions at once. |
| `#cfg(any(target="js", target="wasm"))` | Satisfy any one condition. |
| `#cfg(false)` | Temporarily exclude a block of code (safer than commenting out). |

```moonbit
#cfg(target="js")
extern "js" fn host_now() -> Double = "() => Date.now()"

#cfg(target="native")
extern "C" fn host_now() -> Double = "monotonic_now"
```

## Package-level configuration {#pkg-config}

| Configuration | Description |
|---|---|
| `pkgtype(kind: "executable")` | Executable package; must provide `fn main`. |
| `pkgtype(kind: "foreign_library")` | Library that exports symbols for external calls, paired with `#export_name`. |
| `options(targets: { "a.mbt": ["js"] })` | Filter source files by backend. |
| `options(targets: { "b.mbt": ["not", "js"] })` | Exclude a backend. |
| `warnings = "-unused_value-unused_package"` | Disable specific warnings (e.g. unused variables, unused packages). |

```text
options(
  targets: {
    "platform_js.mbt": [ "js" ],
    "platform_native.mbt": [ "native" ],
    "platform_wasm.mbt": [ "wasm", "wasm-gc" ],
  },
)
```

> **Note** {{bad}} — `extern "C"` fails to compile on the wasm / js backends, and `extern "js"` fails likewise on the native backend. Put FFI for different backends in separate files and isolate them with `options(targets: ...)` or `#cfg`.

> **Note** — After editing `moon.pkg`, rerun `moon check`; package configuration is not hot-reloaded.
