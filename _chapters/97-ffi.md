# FFI 与后端 {#ffi}

同一份 MoonBit 代码可以编译到四个后端；FFI 声明按后端区分，通过条件编译隔离。

## 外部函数 {#extern}

| 示例 | 说明 |
|---|---|
| `extern "C" fn f(x : Int) -> Int = "sym"` | Native 后端：链接 C 符号 `sym`。 |
| `extern "js" fn f() -> Double = "() => Date.now()"` | JS 后端：函数体直接写 JavaScript。 |
| `extern "wasm" fn f() -> Int = "env" "f"` | Wasm 后端：导入模块 `env` 的函数 `f`；内联函数写作 `#|(func ...)`，且不提供函数名。 |
| `#external type Handle` | 外部不透明类型：wasm 为 `externref`，js 为 `any`，native 为 `void*`。 |
| `#borrow(params..)` / `#owned(params..)` | C FFI 指针参数的所有权标注；`params` 是参数名子集，需写在 `extern` 声明之前。 |
| `#export_name("name")` | 导出符号名；只能用于 `pkgtype(kind: "foreign_library")` 的包。 |

```moonbit
extern "js" fn now_ms() -> Double = "() => Date.now()"

test "js ffi" {
  inspect(now_ms() > 0.0, content="true")
}
```

## 后端 {#backends}

| 目标 | 产物 | 典型用途 |
|---|---|---|
| `wasm` | `.wasm` 线性内存模块 | 浏览器、边缘函数、插件。 |
| `wasm-gc` | 使用 Wasm GC 的模块 | 更小的产物，直接与宿主 GC 协作。 |
| `js` | JavaScript（ESM / CJS / IIFE） | Node.js、前端集成。 |
| `native` | 原生可执行文件 | CLI、服务端。 |
| `llvm` | 经由 LLVM 的原生代码 | 需要 LLVM 优化的场景。 |

| 命令 | 说明 |
|---|---|
| `moon build --target js` | 指定后端构建。 |
| `moon check --target all` | 对所有后端做类型检查。 |
| `moon run --target js cmd/main` | 以指定后端运行。 |
| `moon test --target wasm-gc` | 在指定后端跑测试。 |

## 条件编译 {#cfg}

| 写法 | 说明 |
|---|---|
| `#cfg(target="js")` | 仅在 JS 后端编译该声明。 |
| `#cfg(platform="windows")` | 仅在 Windows 原生构建中编译。 |
| `#cfg(not(target="js"))` | 取反。 |
| `#cfg(all(target="native", platform="linux"))` | 同时满足多个条件。 |
| `#cfg(any(target="js", target="wasm"))` | 满足任一条件。 |
| `#cfg(false)` | 临时排除一段代码（比注释更安全）。 |

```moonbit
#cfg(target="js")
extern "js" fn host_now() -> Double = "() => Date.now()"

#cfg(target="native")
extern "C" fn host_now() -> Double = "monotonic_now"
```

## 包级配置 {#pkg-config}

| 配置 | 说明 |
|---|---|
| `pkgtype(kind: "executable")` | 可执行包，必须提供 `fn main`。 |
| `pkgtype(kind: "foreign_library")` | 导出符号给外部调用的库，配合 `#export_name`。 |
| `options(targets: { "a.mbt": ["js"] })` | 按后端筛选源文件。 |
| `options(targets: { "b.mbt": ["not", "js"] })` | 排除某个后端。 |
| `warnings = "-unused_value-unused_package"` | 关闭指定警告（如未使用变量、未使用包）。 |

```text
options(
  targets: {
    "platform_js.mbt": [ "js" ],
    "platform_native.mbt": [ "native" ],
    "platform_wasm.mbt": [ "wasm", "wasm-gc" ],
  },
)
```

> **注意** {{bad}} — `extern "C"` 在 wasm / js 后端会直接编译失败，`extern "js"` 在 native 后端同样失败。把不同后端的 FFI 放进不同文件，用 `options(targets: ...)` 或 `#cfg` 隔离。

> **注意** — 修改 `moon.pkg` 后需要重新运行 `moon check`；包配置不会被热重载。
