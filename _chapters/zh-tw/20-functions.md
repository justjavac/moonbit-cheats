# 函式與行為 {#functions}

函式是 MoonBit 的基本組織單位：頂層函式、方法、閉包共用同一套 `fn` 語法。

## 定義函式 {#fn-defs}

| 範例 | 說明 |
|---|---|
| `fn f(x : Int) -> Int { x + 1 }` | 普通函式；最後一個運算式即回傳值。 |
| `fn f() -> Unit { }` | 無回傳值；`-> Unit` 可省略。 |
| `fn main { }` | 程式進入點，無參數、無回傳值。 |
| `pub fn f() -> Int { 1 }` | 匯出到套件外；預設是 `priv`。 |
| `fn[T] id(x : T) -> T { x }` | **泛型參數寫在 `fn` 之後**，不是函式名稱之後。 |
| `fn[A, B] pair(a : A, b : B) -> (A, B) { (a, b) }` | 多個型別參數。 |
| `fn[T : Show + Eq] f(x : T) -> Unit { }` | 帶 trait 約束的泛型。 |
| `fn f(x~ : Int) -> Int { x }` | **必填標籤參數**，呼叫時必須寫 `x=`。 |
| `fn f(x? : Int = 0) -> Int { x }` | **選填標籤參數**，帶預設值。 |
| `fn f(x : Int, y? : Int = 1) -> Int { x + y }` | 位置參數與標籤參數可混用，標籤參數在後。 |
| `fn f() -> Int raise MyError { ... }` | 宣告可能拋出 `MyError`；錯誤自動向上傳播。 |
| `fn f() -> Int raise { ... }` | 不關心具體錯誤型別時，只寫 `raise`。 |
| `async fn f() -> Int { ... }` | 非同步函式；呼叫端無須 `await`，直接得到結果。 |
| `extern "C" fn f(x : Int) -> Int = "sym"` | 外部函式宣告，見 [FFI](#ffi)。 |
| `fn f() -> Int { return 1 }` | `return` 用於提前回傳；末尾運算式不必寫 `return`。 |

```moonbit
/// 計算階乘；`///` 註解會進入文件並參與測試。
pub fn factorial(n : Int) -> Int {
  if n <= 1 {
    1
  } else {
    n * factorial(n - 1)
  }
}
```

> 頂層函式**預設相互遞迴**，無需前置宣告；區域 `fn` 也可以遞迴。

## 呼叫與標籤參數 {#calls}

| 範例 | 說明 |
|---|---|
| `f(1, 2)` | 位置參數呼叫。 |
| `f(x=1, y=2)` | 標籤參數可按任意順序給出。 |
| `f(x~, y~)` | 簡寫：`x=x, y=y`，同名變數直接傳入。 |
| `f(1)` | 省略帶預設值的選填參數。 |
| `p.area()` | 方法呼叫語法；等價於 `Shape::area(p)`。 |
| `Shape::area(p)` | 明確限定呼叫，避免與同名方法混淆。 |
| `xs.map(fn(x) { x * 2 })` | 把閉包作為值傳入。 |
| `xs.map(double)` | 具名函式同樣是一等值。 |
| `expr \|> f` | 管線：把左側結果作為右側函式的第一個參數。 |
| `expr \|> x => { x + 1 }` | 管線配合匿名函式；`x => expr` 是閉包的簡寫。 |

## 方法與 trait 實作 {#methods}

| 範例 | 說明 |
|---|---|
| `fn Type::method(self : Type) -> Int { ... }` | 為型別加入**固有方法**，可用 `value.method()` 呼叫。 |
| `fn Type::new(x : Int) -> Type { ... }` | 關聯函式（無 `self`），用 `Type::new(1)` 呼叫。 |
| `impl Trait for Type with method(self) { ... }` | 實作 trait 的**一個**方法；多個方法要寫多個 `impl` 區塊。 |
| `pub impl Trait for Type with method(self) { ... }` | 匯出 trait 實作，套件外泛型程式碼才能用。 |
| `pub extend Type with Trait::{method}` | 把 trait 方法**提升**為方法呼叫語法（`value.method()`）。 |
| `impl Add for Vec with add(self, other) { ... }` | 運算子多載，見 [泛型與 trait](#generics)。 |

```moonbit
pub(all) struct Rect {
  width : Double
  height : Double
}

/// 固有方法：第一個參數是 self。
pub fn Rect::area(self : Rect) -> Double {
  self.width * self.height
}

/// 關聯函式：沒有 self。
pub fn Rect::square(side : Double) -> Rect {
  { width: side, height: side }
}

test "methods" {
  let r = Rect::square(2.0)
  inspect(r.area(), content="4")
}
```

## 閉包 {#closures}

| 範例 | 說明 |
|---|---|
| `fn(x) { x * 2 }` | 匿名函式；參數型別可推斷。 |
| `fn(x : Int) -> Int { x * 2 }` | 完整標註的匿名函式。 |
| `x => x * 2` | 單運算式簡寫，常用於 `\|>` 與高階函式。 |
| `let f = fn(x) { x + 1 }` | 閉包是值，可綁定、傳參、回傳。 |
| `fn() { counter.val = counter.val + 1 }` | 閉包擷取外層變數；被擷取的可變狀態用 `Ref`。 |

```moonbit
test "closures" {
  let double = fn(x : Int) -> Int { x * 2 }
  debug_inspect([1, 2, 3].map(double), content="[2, 4, 6]")
  debug_inspect([1, 2, 3].map(x => x + 1), content="[2, 3, 4]")
}
```

## 特殊函式 {#special-fns}

| 範例 | 說明 |
|---|---|
| `test "name" { ... }` | 測試區塊，`moon test` 收集並執行。 |
| `test { ... }` | 匿名測試區塊，名稱自動產生。 |
| `async test "name" { ... }` | 非同步測試。 |
| `fn main { ... }` | 可執行套件進入點，配合 `pkgtype(kind: "executable")`。 |
| `test "bench ..." (b : @bench.T) { b.bench(...) }` | 基準測試：匯入 `moonbitlang/core/bench`，用 `moon bench` 執行（`moon test` 不執行）。 |
| `extern "js" fn f() -> Int = "() => 1"` | JS 後端 FFI，函式主體是 JavaScript 原始碼。 |
| `extern "C" fn f(x : Int) -> Int = "c_symbol"` | Native 後端 FFI。 |

> **陷阱** {{bad}} —— 頂層函式預設相互遞迴，區域 `fn` 也能自己遞迴；但**區域函式之間不能相互遞迴**。遇到「未綁定識別字」時，把其中一個改成頂層函式即可。
