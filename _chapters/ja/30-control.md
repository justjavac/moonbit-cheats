# 制御フロー {#control}

`if`、`match`、ループはいずれも**式**であり、代入の右辺や関数の戻り値として現れます。

## 条件 {#if}

| 例 | 説明 |
|---|---|
| `if x > 0 { "正" } else { "非正" }` | `if` 式は 2 つの分岐の共通型を返す。 |
| `if a { 1 } else if b { 2 } else { 3 }` | `else if` チェーン。 |
| `if cond { do_something() }` | `else` がない場合は `Unit` を返し、文としてのみ使える。 |
| `let x = if cond { 1 } else { 2 }` | 条件式を変数に代入する。 |
| `guard x > 0 else { return }` | **ガード**：条件が成立しないとき `else` ブロックを実行する。代替値を与えることも、`return`/`raise` で発散することもできる。 |
| `guard opt is Some(v) else { fail("空值") }` | ガード + パターンマッチ。成功するとその場で `v` を束縛する。 |

```moonbit
fn sign(x : Int) -> String {
  if x > 0 {
    "positive"
  } else if x < 0 {
    "negative"
  } else {
    "zero"
  }
}
```

## パターンマッチ {#match}

| 例 | 説明 |
|---|---|
| `match x { 0 => "零"; _ => "非零" }` | 基本のマッチ。分岐は改行か `;` で区切る。 |
| `match opt { Some(v) => v; None => 0 }` | `Option` の分割代入。 |
| `match e { Circle(r) => ...; Rect(w, h) => ... }` | enum コンストラクタの分割代入。 |
| `match p { { x, y } => x + y }` | 構造体フィールドの分割代入。 |
| `match xs { [] => 0; [x, .. rest] => x }` | 配列パターン。`.. rest` は残りを束縛する。 |
| `match c { 'a'..='z' => 1; _ => 0 }` | 範囲パターン。 |
| `match x { A \| B => 1; _ => 0 }` | またはパターン。複数のパターンが 1 つの分岐を共有する。 |
| `Some(x) if x > 0 => x` | 分岐ガード。`=>` の前に書く。 |
| `match t { (a, b) => a + b }` | タプルの分割代入。 |
| `match s { "yes" => true; _ => false }` | 文字列リテラルパターン。 |

```moonbit
pub(all) enum Shape {
  Circle(radius~ : Double)
  Rect(width~ : Double, height~ : Double)
  Empty
}

fn area(s : Shape) -> Double {
  match s {
    Circle(radius~) => 3.14159 * radius * radius
    Rect(width~, height~) => width * height
    Empty => 0.0
  }
}
```

## ループ {#loops}

| 例 | 説明 |
|---|---|
| `for x in xs { ... }` | 配列、Map、文字列、イテレータを走査する。 |
| `for i, x in xs { ... }` | 添字と要素を同時に取得する。 |
| `for i in 0..<n { ... }` | 半開区間。`for .. in` とリスト内包表記に使える。 |
| `for i in 0..<=n { ... }` | 閉区間（増加）。`0..=n` もコンパイラは受け付ける。 |
| `for i in n>..0 { ... }` | 降順：始点を含まず、終点を含む。 |
| `for i in n>=..0 { ... }` | 降順：始点と終点を含む。 |
| `[ for x in xs => x * x ]` | リスト内包表記。`=>` の前に `if` でフィルタを書ける。 |
| `for k, v in map { ... }` | Map のキーと値のペアを走査する。順序は未定義。 |
| `while cond { ... }` | 条件ループ。 |
| `while cond { ... } nobreak { ... }` | `nobreak` ブロックはループが**正常終了**したとき（`break` が発火しなかったとき）に実行される。 |
| `for i = 0 { ... continue i + 1 ... break i }` | 関数型ループ。状態を明示的に持ち、`break` で結果を持ち出す。 |
| `for i = 0; i < n; i = i + 1 { ... }` | C スタイルのヘッダ。`,` で複数の状態を持てる。 |
| `for i = 0, sum = 0; i <= n; i = i + 1, sum = sum + i { } nobreak { sum }` | 複数状態 + ループ正常終了時の値。 |
| `break` / `continue` | 現在のループを抜ける / 続ける。`break value` はループ式に `value` を返させる。 |
| `outer~: for x in xs { ... break outer~ v } nobreak { default }` | ラベル付きループ。値付き `break` には、早期脱出しない場合の値を返す `nobreak` が必要。 |

```moonbit
test "loops" {
  // 区間ループ
  let mut sum = 0
  for i in 0..<10 {
    sum = sum + i
  }
  inspect(sum, content="45")

  // 添字付きの走査
  let names = ["a", "b"]
  let mut out = ""
  for i, name in names {
    out = out + "\{i}:\{name};"
  }
  inspect(out, content="0:a;1:b;")

  // 関数型ループ：状態をループヘッダに書く
  let total = for i = 0, acc = 0 {
    if i < 5 {
      continue i + 1, acc + i
    } else {
      break acc
    }
  }
  inspect(total, content="10")
}
```

> **注意** — `loop { ... }` のような状態を持たない関数型ループは非推奨です {{dep}}。無限ループが必要なら `while true { ... }`、状態が必要なら `for state = init { ... }` と書いてください。

## 早期リターンと発散 {#divergence}

| 例 | 説明 |
|---|---|
| `return` | 関数から `Unit` を返す。 |
| `return value` | 値を早期に返す。 |
| `raise MyError::Bad` | エラーを送出する。型としては発散と等価。 |
| `fail("message")` | 汎用の `Failure` を送出する。テストやプロトタイプでよく使う。 |
| `abort("message")` | プログラムを即座に終了する。任意の型（`Never`）を返す。 |
| `panic()` | panic を起こす。引数なし。テストでは `test "panic ..."` と命名するとクラッシュを期待する意味になる。 |
| `defer cleanup()` | スコープを抜けるときに実行する。エラー、`return`、`break`、`continue` も含む。複数の `defer` は逆順に実行される。 |
| `errdefer cleanup()` | スコープがエラーを送出したとき、または async がキャンセルされたときのみ実行する。 |

> **慣用法** {{hot}} — 式で書けるなら `return` は使わないこと。`if`/`match`/ループの結果をそのまま関数の戻り値にすれば、コードは短くなり、分岐漏れも起きにくくなります。
