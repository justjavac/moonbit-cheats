# FFI 與後端 {#ffi}

同一份 MoonBit 程式碼可以編譯到四個後端；FFI 宣告依後端區分，透過條件編譯隔離。

## 外部函式 {#extern}

| 範例 | 說明 |
|---|---|
| `extern "C" fn f(x : Int) -> Int = "sym"` | Native 後端：連結 C 符號 `sym`。 |
| `extern "js" fn f() -> Double = "() => Date.now()"` | JS 後端：函式主體直接寫 JavaScript。 |
| `extern "wasm" fn f() -> Int = "env" "f"` | Wasm 後端：匯入模組 `env` 的函式 `f`；內聯函式寫作 `#|(func ...)`，且不提供函式名稱。 |
| `#external type Handle` | 外部不透明型別：wasm 為 `externref`，js 為 `any`，native 為 `void*`。 |
| `#borrow(params..)` / `#owned(params..)` | C FFI 指標參數的所有權標註；`params` 是參數名稱子集，需寫在 `extern` 宣告之前。 |
| `#export_name("name")` | 匯出符號名稱；只能用於 `pkgtype(kind: "foreign_library")` 的套件。 |

```moonbit
extern "js" fn now_ms() -> Double = "() => Date.now()"

test "js ffi" {
  inspect(now_ms() > 0.0, content="true")
}
```

## 後端 {#backends}

| 目標 | 產物 | 典型用途 |
|---|---|---|
| `wasm` | `.wasm` 線性記憶體模組 | 瀏覽器、邊緣函式、外掛。 |
| `wasm-gc` | 使用 Wasm GC 的模組 | 更小的產物，直接與宿主 GC 協作。 |
| `js` | JavaScript（ESM / CJS / IIFE） | Node.js、前端整合。 |
| `native` | 原生執行檔 | CLI、伺服器端。 |
| `llvm` | 經由 LLVM 的原生程式碼 | 需要 LLVM 最佳化的場景。 |

| 命令 | 說明 |
|---|---|
| `moon build --target js` | 指定後端建置。 |
| `moon check --target all` | 對所有後端做型別檢查。 |
| `moon run --target js cmd/main` | 以指定後端執行。 |
| `moon test --target wasm-gc` | 在指定後端跑測試。 |

## 條件編譯 {#cfg}

| 寫法 | 說明 |
|---|---|
| `#cfg(target="js")` | 僅在 JS 後端編譯該宣告。 |
| `#cfg(platform="windows")` | 僅在 Windows 原生建置中編譯。 |
| `#cfg(not(target="js"))` | 取反。 |
| `#cfg(all(target="native", platform="linux"))` | 同時滿足多個條件。 |
| `#cfg(any(target="js", target="wasm"))` | 滿足任一條件。 |
| `#cfg(false)` | 暫時排除一段程式碼（比註解更安全）。 |

```moonbit
#cfg(target="js")
extern "js" fn host_now() -> Double = "() => Date.now()"

#cfg(target="native")
extern "C" fn host_now() -> Double = "monotonic_now"
```

## 套件級設定 {#pkg-config}

| 設定 | 說明 |
|---|---|
| `pkgtype(kind: "executable")` | 可執行套件，必須提供 `fn main`。 |
| `pkgtype(kind: "foreign_library")` | 匯出符號給外部呼叫的函式庫，配合 `#export_name`。 |
| `options(targets: { "a.mbt": ["js"] })` | 依後端篩選原始碼檔案。 |
| `options(targets: { "b.mbt": ["not", "js"] })` | 排除某個後端。 |
| `warnings = "-unused_value-unused_package"` | 關閉指定警告（如未使用變數、未使用套件）。 |

```text
options(
  targets: {
    "platform_js.mbt": [ "js" ],
    "platform_native.mbt": [ "native" ],
    "platform_wasm.mbt": [ "wasm", "wasm-gc" ],
  },
)
```

> **注意** {{bad}} —— `extern "C"` 在 wasm / js 後端會直接編譯失敗，`extern "js"` 在 native 後端同樣失敗。把不同後端的 FFI 放進不同檔案，用 `options(targets: ...)` 或 `#cfg` 隔離。

> **注意** —— 修改 `moon.pkg` 後需要重新執行 `moon check`；套件設定不會被熱重載。
