# FFI とバックエンド {#ffi}

同じ MoonBit コードを 4 つのバックエンドにコンパイルできます。FFI 宣言はバックエンドごとに分かれ、条件付きコンパイルで分離します。

## 外部関数 {#extern}

| 例 | 説明 |
|---|---|
| `extern "C" fn f(x : Int) -> Int = "sym"` | Native バックエンド。C シンボル `sym` をリンクする。 |
| `extern "js" fn f() -> Double = "() => Date.now()"` | JS バックエンド。関数本体に JavaScript を直接書く。 |
| `extern "wasm" fn f() -> Int = "env" "f"` | Wasm バックエンド。モジュール `env` の関数 `f` をインポートする。インライン関数は `#|(func ...)` と書き、関数名は指定しない。 |
| `#external type Handle` | 外部の不透明型。wasm では `externref`、js では `any`、native では `void*`。 |
| `#borrow(params..)` / `#owned(params..)` | C FFI のポインタ引数の所有権注釈。`params` は引数名の部分集合で、`extern` 宣言の前に書く。 |
| `#export_name("name")` | エクスポートするシンボル名。`pkgtype(kind: "foreign_library")` のパッケージでのみ使える。 |

```moonbit
extern "js" fn now_ms() -> Double = "() => Date.now()"

test "js ffi" {
  inspect(now_ms() > 0.0, content="true")
}
```

## バックエンド {#backends}

| ターゲット | 成果物 | 典型的な用途 |
|---|---|---|
| `wasm` | `.wasm` の線形メモリモジュール | ブラウザ、エッジ関数、プラグイン。 |
| `wasm-gc` | Wasm GC を使うモジュール | より小さな成果物。ホストの GC と直接協調する。 |
| `js` | JavaScript（ESM / CJS / IIFE） | Node.js、フロントエンド統合。 |
| `native` | ネイティブ実行ファイル | CLI、サーバサイド。 |
| `llvm` | LLVM 経由のネイティブコード | LLVM の最適化が必要な場面。 |

| コマンド | 説明 |
|---|---|
| `moon build --target js` | バックエンドを指定してビルド。 |
| `moon check --target all` | すべてのバックエンドで型チェック。 |
| `moon run --target js cmd/main` | 指定したバックエンドで実行。 |
| `moon test --target wasm-gc` | 指定したバックエンドでテストを実行。 |

## 条件付きコンパイル {#cfg}

| 書き方 | 説明 |
|---|---|
| `#cfg(target="js")` | JS バックエンドでのみこの宣言をコンパイル。 |
| `#cfg(platform="windows")` | Windows のネイティブビルドでのみコンパイル。 |
| `#cfg(not(target="js"))` | 否定。 |
| `#cfg(all(target="native", platform="linux"))` | 複数条件を同時に満たす。 |
| `#cfg(any(target="js", target="wasm"))` | いずれかの条件を満たす。 |
| `#cfg(false)` | 一時的にコードの一部を除外（コメントより安全）。 |

```moonbit
#cfg(target="js")
extern "js" fn host_now() -> Double = "() => Date.now()"

#cfg(target="native")
extern "C" fn host_now() -> Double = "monotonic_now"
```

## パッケージ設定 {#pkg-config}

| 設定 | 説明 |
|---|---|
| `pkgtype(kind: "executable")` | 実行可能パッケージ。`fn main` を必ず提供する。 |
| `pkgtype(kind: "foreign_library")` | 外部から呼び出せるようシンボルをエクスポートするライブラリ。`#export_name` と組み合わせる。 |
| `options(targets: { "a.mbt": ["js"] })` | バックエンド別にソースファイルを絞り込む。 |
| `options(targets: { "b.mbt": ["not", "js"] })` | 特定のバックエンドを除外。 |
| `warnings = "-unused_value-unused_package"` | 指定した警告を無効化（未使用変数、未使用パッケージなど）。 |

```text
options(
  targets: {
    "platform_js.mbt": [ "js" ],
    "platform_native.mbt": [ "native" ],
    "platform_wasm.mbt": [ "wasm", "wasm-gc" ],
  },
)
```

> **注意** {{bad}} — `extern "C"` は wasm / js バックエンドではそのままコンパイルに失敗し、`extern "js"` も native バックエンドでは同様に失敗します。バックエンドごとの FFI は別ファイルに分け、`options(targets: ...)` か `#cfg` で分離してください。

> **注意** — `moon.pkg` を変更したら `moon check` を再実行する必要があります。パッケージ設定はホットリロードされません。
