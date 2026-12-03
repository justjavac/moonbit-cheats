# パターンマッチ {#patterns}

パターンは `match` の分岐、`guard`、`let` の分割代入、`is` 式に現れます。コンパイラは**網羅性**を検査するため、分岐漏れはそのままエラーになります。

## パターン早見表 {#pattern-kinds}

| パターン | 説明 |
|---|---|
| `_` | ワイルドカード。任意の値にマッチし、束縛しない。 |
| `x` | 変数パターン。値全体を束縛する（小文字始まり）。 |
| `42` / `"ok"` / `'a'` / `true` | リテラルパターン。 |
| `Some(x)` / `None` | `Option` コンストラクタパターン。 |
| `Ok(v)` / `Err(e)` | `Result` コンストラクタパターン。 |
| `Circle(radius~)` | enum コンストラクタ + **ラベル付きフィールド**の分割代入。 |
| `Circle(radius=r)` | 同上。フィールド名を明示的に書く。 |
| `Rect(w, h)` | 位置引数コンストラクタの分割代入。 |
| `Empty` | 引数なしコンストラクタパターン。 |
| `{ x, y }` | 構造体フィールドの分割代入。フィールド名がそのまま束縛名になる。 |
| `{ x, .. }` | 一部のフィールドだけ取り出し、残りは無視する。 |
| `(a, b)` | タプルの分割代入。 |
| `[]` / `[x]` / `[x, .. rest]` | 配列パターン。`.. rest` は残りのスライス（`ArrayView`）を束縛する。 |
| `[first, .. _middle, last]` | 先頭と末尾を同時に取り、中間は無視する。 |
| `A \| B` | またはパターン。複数のパターンが 1 つの分岐を共有する。 |
| `'a'..='z'` | 範囲パターン（文字、整数）。 |
| `pat if cond` | 分岐ガード。まずマッチし、次に条件を判定する。 |
| `x is Some(_)` | `is` 式。`Bool` を返し、`if`/`guard` で直接使える。 |

## match での使用 {#match-patterns}

```moonbit
fn describe(xs : Array[Int]) -> String {
  match xs {
    [] => "空"
    [x] => "一个元素：\{x}"
    [first, .. rest] if rest.length() > 2 => "长数组，首项 \{first}"
    [first, .. _] => "短数组，首项 \{first}"
  }
}
```

```moonbit
fn classify(c : Char) -> String {
  match c {
    '0'..='9' => "digit"
    'a'..='z' | 'A'..='Z' => "letter"
    ' ' | '\t' | '\n' => "space"
    _ => "other"
  }
}
```

## 分割代入とガード {#destructure}

| 書き方 | 説明 |
|---|---|
| `let (a, b) = (1, 2)` | タプルの分割代入。網羅的でなければならない。 |
| `guard p is { x, y } else { return }` | 構造体の分割代入 + ガード。失敗時は早期に抜ける。 |
| `guard xs is [first, .. rest] else { ... }` | 配列の分割代入 + ガード。 |
| `if opt is Some(v) { use(v) }` | `is` が `if` の中で `v` を束縛する。 |
| `if r is Err(e) { log(e) }` | `Result` の分岐を検査する。 |
| `match e { Circle(radius~) => radius; _ => 0.0 }` | 1 つのフィールドだけ関心があるときはラベルで直接束縛する。 |

```moonbit
fn first_or_zero(xs : Array[Int]) -> Int {
  guard xs is [first, .. _] else { return 0 }
  first
}

test "is binding" {
  let opt : Int? = Some(3)
  if opt is Some(v) {
    inspect(v, content="3")
  }
}
```

> **注意** {{bad}} — `let Some(x) = opt` は正しいバインディングではありません。`let` は**失敗しない**パターンしか受け付けません。失敗しうる分割代入には `match`、`guard ... else`、`if ... is` を使ってください。

> **慣用法** {{hot}} — ネストした `if` より `match` を優先してください。「コンストラクタ + ガード」を同じ行に書けば、読む人はすべての分岐条件を一度に把握できます。
