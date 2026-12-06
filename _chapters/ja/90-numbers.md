# 数値と変換 {#numbers}

MoonBit の整数リテラルは**対象の型**に応じてオーバーロードされます。同じ `1` を `Int`、`Int64`、`Byte`、`Double` に代入できます。

## 型とリテラル {#number-literals}

| 例 | 説明 |
|---|---|
| `42` | 10 進整数。型は文脈で決まり、デフォルトは `Int`。 |
| `1_000_000` | アンダースコア区切り。可読性を上げる。 |
| `0xFF` / `0b1010` | 16 進 / 2 進リテラル。 |
| `1.5` / `1.5e3` / `1.5e-3` | 浮動小数点リテラル。デフォルトは `Double`。 |
| `let x : Int64 = 1` | 対象の型を明示的に注釈。 |
| `let b : Byte = 3` | バイトリテラル。`b"abc"` はバイト列。 |
| `'A'` | 文字リテラル。`'A'.to_int()` は 65 になる。 |
| `true` / `false` | 真偽値リテラル。 |

| 型 | 幅 | 説明 |
|---|---|---|
| `Int` | 32 ビット符号付き | `Int32` の別名。最もよく使う。 |
| `Int64` / `UInt64` | 64 ビット | 大きな整数、タイムスタンプ。 |
| `UInt` | 32 ビット符号なし | `UInt32` の別名。 |
| `Int16` / `UInt16` | 16 ビット | `String` の code unit に対応。 |
| `Byte` | 8 ビット符号なし | バイトバッファ、バイナリプロトコル。 |
| `Double` / `Float` | 64 / 32 ビット浮動小数点 | デフォルトの浮動小数点型は `Double`。 |

## 演算 {#number-operators}

| 例 | 説明 |
|---|---|
| `a + b` / `a - b` / `a * b` / `a / b` / `a % b` | 算術演算。整数除算は**ゼロ方向に切り捨て**。 |
| `-7 / 2 == -3` | 切り捨てであり、床関数ではない。 |
| `-7 % 2 == -1` | 剰余の符号は被除数に従う。 |
| `a & b` / `a \| b` / `a ^ b` | ビットごとの AND / OR / XOR。 |
| `a << n` / `a >> n` | 左シフト / 右シフト。 |
| `a == b` / `a != b` | 等値比較。 |
| `a < b` / `a <= b` / `a > b` / `a >= b` | 大小比較。 |
| `a && b` / `a \|\| b` / `!a` | 論理 AND / OR / NOT（短絡評価）。 |

## 変換 {#conversions}

| 例 | 説明 |
|---|---|
| `i.to_int64()` | `Int` → `Int64`。 |
| `i.to_double()` | 整数 → `Double`。 |
| `i.reinterpret_as_uint()` | 符号付き → 符号なし（ビット列の再解釈）。 |
| `i.to_uint()` {{dep}} | 古い書き方。`reinterpret_as_uint()` を使ってください。 |
| `d.to_int()` | `Double` → `Int`。小数部を**切り捨て**。 |
| `d.to_int64()` | `Double` → `Int64`。 |
| `b.to_int()` | `Byte` → `Int`。 |
| `f.to_double()` | `Float` → `Double`。 |
| `c.to_int()` | `Char` → Unicode コードポイント。 |
| `(66).to_char()` | コードポイント → `Char?`。範囲外は `None`。 |
| `i.to_string()` | 文字列に変換。 |
| `i.to_string(radix=16)` | 基数を指定して出力。リテラルからメソッドを呼ぶときは括弧が必要：`(42).to_string(radix=16)`。 |
| `@string.parse_int("42")` | 文字列 → 整数。失敗時は `raise`。 |

```moonbit
test "numbers" {
  inspect(1_000_000, content="1000000")
  inspect(0xFF, content="255")
  inspect(0b1010, content="10")
  inspect((42).to_string(radix=16), content="2a")
  inspect((-7) / 2, content="-3")
  inspect('A'.to_int(), content="65")
  debug_inspect((66).to_char(), content="Some('B')")
}
```

## 数学 {#math}

| 例 | 説明 |
|---|---|
| `(-3).abs()` または `Int::abs(-3)` | 絶対値。 |
| `d.sqrt()` | 平方根。 |
| `@math.pow(2.0, 10.0)` | 累乗。`d.pow()` は非推奨なので `@math.pow` を使う。 |
| `d.floor()` / `d.ceil()` / `d.round()` | 床 / 天井 / 四捨五入。 |
| `@math.trunc(d)` | 小数部を切り捨て。 |
| `@math.sin(x)` / `@math.cos(x)` / `@math.tan(x)` | 三角関数。 |
| `@math.ln(x)` / `@math.log2(x)` / `@math.log10(x)` | 対数。 |
| `@math.exp(x)` | 指数関数。 |
| `@math.hypot(x, y)` | 直角三角形の斜辺。 |
| `Float` 版 | 上記の関数の多くには `f` 接尾辞の版があり、`@math.sinf`、`@math.cosf`、`@math.powf` など。 |

```moonbit
test "math" {
  inspect(9.0.sqrt(), content="3")
  inspect(@math.pow(2.0, 10.0), content="1024")
  inspect(3.7.floor(), content="3")
  inspect(3.7.ceil(), content="4")
  inspect(3.5.round(), content="4")
}
```

> **注意** {{bad}} — 浮動小数点の比較で `a == b` と書かないでください。差のしきい値 `(a - b).abs() < 1e-9` を使います。NaN はどの値とも（自分自身とも）等しくなりません。

> **性能** — 整数演算はデフォルトで 32 ビットです。広い範囲の計数（バイト数、タイムスタンプ）が必要なときは明示的に `Int64` / `UInt64` を使い、オーバーフローしてから調べる事態を避けてください。
