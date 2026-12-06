# 資料結構 {#data}

MoonBit 用 `struct`、`enum`、`type` 三個關鍵字定義全部具名型別；沒有 class、繼承與 null。

## 定義型別 {#type-defs}

| 範例 | 說明 |
|---|---|
| `struct S { x : Int; y : String }` | 定義**結構體**，欄位預設不可變。 |
| `struct S { mut x : Int }` | `mut` 欄位可在原值上修改；含 `mut` 欄位的結構體以參照傳遞。 |
| `struct P(Int, String)` | **元組結構體**，用 `.0`、`.1` 存取；適合做輕量包裝。 |
| `struct H((Int) -> Unit)` | 單欄位 newtype，常用於給函式型別一個名稱。 |
| `struct S {}` | 空結構體；用 `S::{}` 建構（`{}` 會被解析為空 Map）。 |
| `pub struct S { x : Int }` | 套件外**可讀、可模式匹配**，但不能建構。 |
| `pub(all) struct S { x : Int }` | 套件外**可讀且可建構**；需要外部 `S::{ x: 1 }` 時用它。 |
| `enum E { A; B(Int); C(x~ : Int) }` | 定義**列舉**（代數資料型別）：無參數、位置參數、帶標籤參數三種建構子。 |
| `enum E[T] { Leaf(T); Node(E[T], E[T]) }` | 泛型遞迴列舉，建構子必須大寫開頭。 |
| `#derive(Debug, Eq, Compare)` | 在型別宣告**之前**衍生 trait 實作。 |
| `type UserId = Int` | 型別別名，零執行階段開銷；與 `Int` 完全等價，不能當獨立型別用。 |
| `priv struct S` | 明確私有（套件內可見）；頂層宣告預設就是私有。 |

```moonbit
#derive(Debug, Eq, Compare)
pub(all) struct Point {
  x : Int
  mut y : Int
}

pub(all) enum Shape {
  Circle(radius~ : Double)
  Rect(width~ : Double, height~ : Double)
  Empty
}
```

## 綁定與常數 {#bindings}

| 範例 | 說明 |
|---|---|
| `let x = 1` | 不可變綁定；型別通常可推斷。 |
| `let mut y = 2`<br>`y = y + 1` | 可變綁定，**只允許區域變數**；全域與欄位需明確 `mut`。 |
| `let x : Int64 = 1` | 明確型別標註；整數字面量依目標型別多載。 |
| `let (a, b) = (1, 2)` | 元組解構綁定。 |
| `let Some(x) = opt` {{bad}} | 不可失敗的模式不能直接綁定，請用 `match` 或 `guard`。 |
| `const PI : Double = 3.14159` | 編譯期常數，必須標註型別。 |
| `let greeting : String = "hi"` | 頂層不可變全域值，一般需要型別標註。 |
| `let mut counter : Int = 0` {{bad}} | 頂層 `let` 不能 `mut`；需要可變狀態請用 `Ref` 或結構體欄位。 |

## 建構與存取 {#construct}

| 範例 | 說明 |
|---|---|
| `Point::{ x: 1, y: 2 }` | 建構結構體；`Type::` 前綴在型別已知時可省略。 |
| `{ x: 1, y: 2 }` | 目標型別已知時的簡寫（函式參數、回傳值、標註過的 `let`）。 |
| `Point::{ ..p, y: 3 }` | **結構體更新**：複製 `p` 的其餘欄位，覆蓋 `y`。 |
| `p.x` | 具名欄位存取。 |
| `p.0` | 元組結構體的位置欄位存取。 |
| `p.y = 3` | 僅當欄位宣告為 `mut` 且 `p` 可寫時合法。 |
| `Shape::Circle(radius=1.0)` | 列舉建構子；帶標籤參數用 `name=` 或 `name~`。 |
| `Shape::Empty` | 無參數建構子就是一個值。 |
| `(1, "a")` | 元組；元素型別可不同。 |
| `()` | 單位值，也是單位型別；函式無回傳值時回傳它。 |
| `[1, 2, 3]` | 陣列字面量，型別 `Array[Int]`。 |
| `{ "a": 1, "b": 2 }` | Map 字面量，型別 `Map[String, Int]`。 |
| `Ref(0)` | 可變儲存格；用 `r.val` 讀寫。 |

## 內建型別 {#builtin-types}

| 型別 | 說明 |
|---|---|
| `Int` | 32 位元有號整數（`Int32` 的別名）。 |
| `Int64` / `UInt64` | 64 位元整數。 |
| `UInt` | 32 位元無號整數（`UInt32`）。 |
| `Int16` / `UInt16` | 16 位元整數。 |
| `Byte` | 8 位元無號位元組。 |
| `Double` / `Float` | 64 位元 / 32 位元浮點數。 |
| `Bool` | `true` / `false`。 |
| `Char` | Unicode 純量值；字面量 `'a'`、`'\n'`、`'中'`。 |
| `String` | **不可變 UTF-16** 字串；`s[i]` 回傳 code unit（`UInt16`）。 |
| `StringView` | 字串切片視圖，`s[:]` 取得，零複製。 |
| `Bytes` / `BytesView` | 不可變位元組序列與視圖，字面量 `b"abc"`。 |
| `Array[T]` | 可變長陣列，參照語意。 |
| `FixedArray[T]` | 定長陣列，建立後長度不變。 |
| `ArrayView[T]` | 陣列視圖，`a[:]` 或 `a[1:3]` 取得。 |
| `Map[K, V]` | 雜湊表；走訪順序未定義，不要依賴插入順序。 |
| `Set[T]` | 雜湊集合，來自 `moonbitlang/core/hashset`，寫作 `@hashset.HashSet[T]`。 |
| `Option[T]` / `T?` | `Some(v)` 或 `None`，取代 null。 |
| `Result[T, E]` | `Ok(v)` 或 `Err(e)`，用於明確錯誤值。 |
| `Unit` | 單位型別，值寫作 `()`。 |
| `Ref[T]` | 可變參照儲存格，用於讓原始型別可按參照修改。 |

> **注意** {{bad}} —— `String` 是 UTF-16，`s.length()` 數的是 **code unit** 而不是字元數；emoji 等增補平面字元佔兩個 code unit。要按字元計數用 `s.char_length()`。
