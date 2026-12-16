# Toolchain {#tooling}

A single `moon` command covers creating, building, running, testing, formatting, docs, and publishing; there is no separate package manager or build script.

## Common commands {#commands}

| Command | Description |
|---|---|
| `moon new hello` | Create a module and generate a minimal runnable project. |
| `moon check` | Type-check without emitting binaries; the fastest inner-loop feedback. |
| `moon check --target all` | Check all backends. |
| `moon build` | Build the current module. |
| `moon build --target js --release` | Specify the backend and optimization mode. |
| `moon run cmd/main` | Run an executable package. |
| `moon test` | Run all tests. |
| `moon test -u` | Update `inspect` snapshots. |
| `moon test -p path/to/package` | Test only the specified package; the flag can be repeated. |
| `moon test path/to/file.mbt` | Run only the tests in the specified file. |
| `moon test -i 3` | Run only the 3rd test; used with a single file, and also supports a left-inclusive, right-exclusive range such as `0-2`. |
| `moon fmt` | Format code. |
| `moon fix` | Apply fixes attached to diagnostics (experimental); migrates some deprecated syntax and APIs. |
| `moon info` | Generate `.mbti` interface files and review API changes. |
| `moon doc --serve` | Start a local docs server (default 127.0.0.1:3000). |
| `moon add moonbitlang/x` | Add a dependency and write it to `moon.mod`. |
| `moon remove moonbitlang/x` | Remove a dependency. |
| `moon tree` | View the dependency tree. |
| `moon clean` | Clean build artifacts. |
| `moon bench` | Run benchmarks. |
| `moon coverage analyze` | Analyze test coverage. |
| `moon login` / `moon publish` | Log in and publish to mooncakes.io. |
| `moon upgrade` | Upgrade the toolchain. |

## Project structure {#anatomy}

```text
hello/
├── moon.mod              # Module metadata (name, version, dependencies)
├── moon.pkg              # Root package configuration
├── hello.mbt             # Root package source
├── hello_test.mbt        # Black-box tests: can only call the public API
├── hello_wbtest.mbt      # White-box tests: can access private members in the package
├── cmd/
│   └── main/
│       ├── moon.pkg      # pkgtype(kind: "executable")
│       └── main.mbt      # fn main { ... }
├── src/
│   ├── moon.pkg
│   └── lib.mbt
└── _build/               # Build artifacts (do not commit)
```

| Rule | Description |
|---|---|
| One directory = one package | A directory is only recognized if it contains `moon.pkg`. |
| Package name = path | Write `user/module/subdir` in dependencies and call with `@subdir.func()`. |
| `*_test.mbt` | Black-box tests; can only see `pub` APIs. |
| `*_wbtest.mbt` | White-box tests; can test private implementations. |
| File order is irrelevant | File order within a package does not affect compilation. |
| `///\|` separates top-level blocks | The official recommendation is to separate top-level items with `///\|` so tools can process them block by block. |

## moon.mod {#moon-mod}

```text
name = "justjavac/hello"
version = "0.1.0"
readme = "README.md"
repository = "https://github.com/justjavac/hello"
license = "Apache-2.0"
keywords = [ "demo" ]
preferred_target = "js"
description = "demo module"
```

| Field | Description |
|---|---|
| `name` | Publish name, format `user/module`. |
| `version` | Semantic version. |
| `preferred_target` | Default backend for `moon run` / `moon test`. |
| `readme` / `repository` / `license` | Information shown on the publish page. |
| Dependencies | Added with `moon add`; no need to write version numbers by hand. |

## moon.pkg {#moon-pkg}

```text
import {
  "justjavac/hello/src" @src,
  "moonbitlang/core/env",
}

pkgtype(kind: "executable")
```

| Configuration | Description |
|---|---|
| `import { "路径" @别名 }` | Import a package; when the alias is omitted, the last path segment is used. |
| `import { ... } for "test"` | A dependency visible only to tests. |
| `pkgtype(kind: "executable")` | Executable package. |
| `pkgtype(kind: "foreign_library")` | Library that exports symbols. |
| `options(targets: { ... })` | Filter source files by backend. |
| `warnings = "-unused_value-unused_package"` | Disable specific warnings. |

## Testing {#testing}

| Form | Description |
|---|---|
| `test "name" { ... }` | Named test block. |
| `test { ... }` | Anonymous test block. |
| `inspect(value, content="expected")` | Snapshot assertion; `moon test -u` updates it automatically. |
| `inspect(value)` | Leave it empty first, then run `-u` to fill in the actual value. |
| `debug_inspect(value, content=...)` | Renders via `Debug`; use it for arrays, `Option`, `Map` and other containers. |
| `@json.json_inspect(value, content={ ... })` | Structured snapshot with more readable output. |
| `assert_eq(a, b)` | Equality assertion; prints both sides on failure. |
| `assert_true(cond)` / `assert_false(cond)` | Boolean assertion. |
| `test "panic ..." { ... }` | Convention: a name starting with `panic` marks an expected crash. |
| `try Ok(f()) catch { e => Err(e) }` | Test a function that may raise. |

```moonbit
test "inspect" {
  let result = 1 + 1
  inspect(result, content="2")
  assert_eq(result, 2)
  assert_true(result > 1)
}
```

> **Tip** — Snapshot tests turn "changing behavior" into a visible diff: run `moon test` to see the failure, then `moon test -u` to accept the new values, and finally review the snapshot change in code review.

## Docs and publishing {#docs}

| Form / command | Description |
|---|---|
| `/// doc comment` | Generate API docs; code blocks inside are checked by `moon test`. |
| `moon doc --serve` | Preview docs locally. |
| `moon info` | Update `.mbti` and check whether the public API changed unexpectedly. |
| `moon login` | Log in to a mooncakes.io account. |
| `moon publish` | Publish the current version. |
| `moon add user/pkg@0.1.0` | Reference a specific version. |

> **Note** {{bad}} — Do not commit `_build/` to the repository; build artifacts and interface files should all be regenerated by `moon`.
