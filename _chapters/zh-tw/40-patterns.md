# 模式匹配 {#patterns}

模式出現在 `match` 分支、`guard`、`let` 解構與 `is` 運算式中。編譯器檢查**窮盡性**：漏掉分支會直接報錯。

## 模式速查 {#pattern-kinds}

| 模式 | 說明 |
|---|---|
| `_` | 萬用字元，匹配任何值且不綁定。 |
| `x` | 變數模式，綁定整個值（小寫開頭）。 |
| `42` / `"ok"` / `'a'` / `true` | 字面量模式。 |
| `Some(x)` / `None` | `Option` 建構子模式。 |
| `Ok(v)` / `Err(e)` | `Result` 建構子模式。 |
| `Circle(radius~)` | 列舉建構子 + **標籤欄位**解構。 |
| `Circle(radius=r)` | 同上，明確寫出欄位名稱。 |
| `Rect(w, h)` | 位置參數建構子解構。 |
| `Empty` | 無參數建構子模式。 |
| `{ x, y }` | 結構體欄位解構，欄位名稱即綁定名稱。 |
| `{ x, .. }` | 只取部分欄位，其餘忽略。 |
| `(a, b)` | 元組解構。 |
| `[]` / `[x]` / `[x, .. rest]` | 陣列模式；`.. rest` 綁定剩餘切片（`ArrayView`）。 |
| `[first, .. _middle, last]` | 同時取首尾，中間忽略。 |
| `A \| B` | 或模式，多個模式共用一個分支。 |
| `'a'..='z'` | 區間模式（字元、整數）。 |
| `pat if cond` | 分支守衛：先匹配再判斷條件。 |
| `x is Some(_)` | `is` 運算式，回傳 `Bool`，可直接用於 `if`/`guard`。 |

## 在 match 中使用 {#match-patterns}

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

## 解構與守衛 {#destructure}

| 寫法 | 說明 |
|---|---|
| `let (a, b) = (1, 2)` | 元組解構，必須窮盡。 |
| `guard p is { x, y } else { return }` | 結構體解構 + 守衛，失敗時提前離開。 |
| `guard xs is [first, .. rest] else { ... }` | 陣列解構 + 守衛。 |
| `if opt is Some(v) { use(v) }` | `is` 在 `if` 中綁定 `v`。 |
| `if r is Err(e) { log(e) }` | 檢查 `Result` 分支。 |
| `match e { Circle(radius~) => radius; _ => 0.0 }` | 只關心一個欄位時直接用標籤綁定。 |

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

> **注意** {{bad}} —— `let Some(x) = opt` 不是合法綁定：`let` 只接受**不可失敗**的模式。可失敗的解構請用 `match`、`guard ... else` 或 `if ... is`。

> **慣用法** {{hot}} —— 優先使用 `match` 而不是巢狀 `if`；把「建構子 + 守衛」寫在同一行，讀者能一次看清所有分支條件。
