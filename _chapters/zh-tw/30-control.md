# 控制流 {#control}

`if`、`match`、迴圈全部是**運算式**，可以出現在賦值右側或作為函式回傳值。

## 條件 {#if}

| 範例 | 說明 |
|---|---|
| `if x > 0 { "正" } else { "非正" }` | `if` 運算式回傳兩個分支的共同型別。 |
| `if a { 1 } else if b { 2 } else { 3 }` | `else if` 鏈。 |
| `if cond { do_something() }` | 無 `else` 時回傳 `Unit`，只能當敘述用。 |
| `let x = if cond { 1 } else { 2 }` | 把條件運算式賦值給變數。 |
| `guard x > 0 else { return }` | **守衛**：條件不成立時執行 `else` 區塊；可給替代值，也可用 `return`/`raise` 發散。 |
| `guard opt is Some(v) else { fail("空值") }` | 守衛 + 模式匹配，成功後就地綁定 `v`。 |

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

## 模式匹配 {#match}

| 範例 | 說明 |
|---|---|
| `match x { 0 => "零"; _ => "非零" }` | 基本匹配；分支用換行或 `;` 分隔。 |
| `match opt { Some(v) => v; None => 0 }` | 解構 `Option`。 |
| `match e { Circle(r) => ...; Rect(w, h) => ... }` | 解構列舉建構子。 |
| `match p { { x, y } => x + y }` | 解構結構體欄位。 |
| `match xs { [] => 0; [x, .. rest] => x }` | 陣列模式；`.. rest` 綁定剩餘部分。 |
| `match c { 'a'..='z' => 1; _ => 0 }` | 區間模式。 |
| `match x { A \| B => 1; _ => 0 }` | 或模式，多個模式共用分支。 |
| `Some(x) if x > 0 => x` | 分支守衛，寫在 `=>` 之前。 |
| `match t { (a, b) => a + b }` | 元組解構。 |
| `match s { "yes" => true; _ => false }` | 字串字面量模式。 |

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

## 迴圈 {#loops}

| 範例 | 說明 |
|---|---|
| `for x in xs { ... }` | 走訪陣列、Map、字串、迭代器。 |
| `for i, x in xs { ... }` | 同時取得索引與元素。 |
| `for i in 0..<n { ... }` | 左閉右開區間；可用於 `for .. in` 與清單推導。 |
| `for i in 0..<=n { ... }` | 遞增閉區間（編譯器也接受 `0..=n`）。 |
| `for i in n>..0 { ... }` | 遞減：不含起點，含終點。 |
| `for i in n>=..0 { ... }` | 遞減：含起點與終點。 |
| `[ for x in xs => x * x ]` | 清單推導；`=>` 前可加 `if` 過濾。 |
| `for k, v in map { ... }` | 走訪 Map 的鍵值對；順序未定義。 |
| `while cond { ... }` | 條件迴圈。 |
| `while cond { ... } nobreak { ... }` | `nobreak` 區塊在迴圈**正常結束**（未觸發 `break`）時執行。 |
| `for i = 0 { ... continue i + 1 ... break i }` | 函式式迴圈：明確攜帶狀態，`break` 帶出結果。 |
| `for i = 0; i < n; i = i + 1 { ... }` | C 風格頭部；可用 `,` 攜帶多個狀態。 |
| `for i = 0, sum = 0; i <= n; i = i + 1, sum = sum + i { } nobreak { sum }` | 多狀態 + 迴圈正常結束時的取值。 |
| `break` / `continue` | 跳出 / 繼續目前迴圈；`break value` 讓迴圈運算式回傳 `value`。 |
| `outer~: for x in xs { ... break outer~ v } nobreak { default }` | 標籤迴圈；帶值 `break` 時需要 `nobreak` 提供未提前離開的結果。 |

```moonbit
test "loops" {
  // 區間迴圈
  let mut sum = 0
  for i in 0..<10 {
    sum = sum + i
  }
  inspect(sum, content="45")

  // 帶索引走訪
  let names = ["a", "b"]
  let mut out = ""
  for i, name in names {
    out = out + "\{i}:\{name};"
  }
  inspect(out, content="0:a;1:b;")

  // 函式式迴圈：把狀態寫進迴圈頭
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

> **注意** —— `loop { ... }` 這種無狀態的函式式迴圈已棄用 {{dep}}；需要無限迴圈時寫 `while true { ... }`，需要狀態時寫 `for state = init { ... }`。

## 提前回傳與發散 {#divergence}

| 範例 | 說明 |
|---|---|
| `return` | 從函式回傳 `Unit`。 |
| `return value` | 提前回傳一個值。 |
| `raise MyError::Bad` | 拋出錯誤，型別上等價於發散。 |
| `fail("message")` | 拋出通用 `Failure`，常用於測試與原型。 |
| `abort("message")` | 立即終止程式，回傳任意型別（`Never`）。 |
| `panic()` | 觸發 panic，無參數；測試中把案例命名為 `test "panic ..."` 表示預期崩潰。 |
| `defer cleanup()` | 離開作用域時執行，包括錯誤、`return`、`break`、`continue`；多個 `defer` 逆序執行。 |
| `errdefer cleanup()` | 僅當作用域拋錯或 async 被取消時執行。 |

> **慣用法** {{hot}} —— 能用運算式就不用 `return`：`if`/`match`/迴圈的結果直接作為函式回傳值，程式碼更短且不易漏分支。
