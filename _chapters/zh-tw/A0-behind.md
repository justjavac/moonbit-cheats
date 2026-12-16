# 幕後 {#behind}

理解這三件事，能解釋大部分 MoonBit 的行為：**多後端編譯**、**參照語意 + GC**、**語法糖展開**。

## 編譯管線 {#pipeline}

| 階段 | 說明 |
|---|---|
| 原始碼 | `.mbt` 原始碼檔案，依目錄組成**套件**，依 `moon.mod` 組成**模組**。 |
| 型別檢查 | `moon check` 只檢查不產碼；同時產生 `.mbti` 介面檔案。 |
| 單態化 | 泛型在編譯期依實際型別展開，執行階段沒有型別抹除開銷。 |
| 後端產碼 | 依目標產生 wasm / wasm-gc / js / native / llvm 產物。 |
| 執行 | wasm 用 `moonrun`，js 用 Node/瀏覽器，native / llvm 直接執行。 |

| 概念 | 對應物 |
|---|---|
| 模組（module） | 一個 `moon.mod`，發布到 mooncakes 的單位。 |
| 套件（package） | 一個目錄 + `moon.pkg`，是可見性邊界。 |
| 介面（`.mbti`） | `moon info` 產生的套件公開簽章，用於快速審查 API 變動。 |

## 記憶體模型 {#memory}

| 事實 | 含義 |
|---|---|
| 有 GC | 不需要手寫釋放，也沒有生命週期標註。 |
| 預設參照語意 | 陣列、Map、含 `mut` 欄位的結構體傳入函式後是同一份資料。 |
| 不可變值可被最佳化複製 | 語意上仍是值，編譯器可自行決定複製時機。 |
| `Ref[T]` | 給原始型別（`Int`、`Double` 等）提供可按參照修改的儲存格。 |
| 無 null | 用 `Option[T]` / `T?` 表達缺失。 |
| 字串不可變 | 所有「修改」都回傳新 `String`。 |

```moonbit
struct Counter {
  mut value : Int
}

fn bump(c : Counter) -> Unit {
  c.value = c.value + 1 // 修改的是呼叫端的物件
}

test "reference semantics" {
  let c = Counter::{ value: 0 }
  bump(c)
  inspect(c.value, content="1")
}
```

| 想要的效果 | 寫法 |
|---|---|
| 函式內修改呼叫端的結構體 | 欄位宣告 `mut`，直接賦值。 |
| 函式內修改呼叫端的整數 | 參數用 `Ref[Int]`，讀寫 `r.val`。 |
| 函式內不修改呼叫端 | 傳入副本：`a.copy()`、`a[:].to_owned()`，或建構新值。 |
| 共享可變狀態 | `Ref[T]` + 閉包，或含 `mut` 欄位的結構體。 |

## 語法糖對照 {#sugar}

| 寫法 | 展開為 |
|---|---|
| `a + b` | `Add::add(a, b)` |
| `-a` | `Neg::neg(a)` |
| `a == b` | `Eq::equal(a, b)` |
| `a < b` | `Compare::compare(a, b)` 的結果與 0 比較 |
| `a[i]` | `at(a, i)` |
| `a[i] = v` | `set(a, i, v)` |
| `a[1:3]` | 視圖切片（`ArrayView` / `StringView`） |
| `for x in xs` | 呼叫 `xs.iter()` 並逐個取出 |
| `"\{x}"` | 用 `Show` 把 `x` 算繪進字串 |
| `x \|> f` | `f(x)` |
| `p.area()` | `Type::area(p)` |
| `S::{ x: 1 }` | 結構體字面量建構 |
| `if c { a } else { b }` | 三元運算式（有回傳值） |
| `test "name" { ... }` | 註冊一個測試案例 |

> **提示** —— 遇到「型別不匹配」時，先把語法糖展開成明確呼叫（例如把 `a + b` 寫成 `Add::add(a, b)`），錯誤訊息往往立刻變得清晰。
