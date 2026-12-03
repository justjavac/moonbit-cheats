# 泛型與 trait {#generics}

MoonBit 的抽象機制只有兩個：**泛型**（編譯期單態化）與 **trait**（行為約束）。沒有繼承，也沒有虛擬表語法。

## 泛型 {#generic}

| 範例 | 說明 |
|---|---|
| `fn[T] id(x : T) -> T { x }` | 型別參數寫在 `fn` 之後。 |
| `fn[A, B] pair(a : A, b : B) -> (A, B) { (a, b) }` | 多個型別參數。 |
| `fn[T : Show] f(x : T) -> String { x.to_string() }` | 用 trait 約束型別參數，`+` 連接多個約束。 |
| `struct Box[T] { value : T }` | 泛型結構體。 |
| `enum Tree[T] { Leaf(T); Node(Tree[T], Tree[T]) }` | 泛型遞迴列舉。 |
| `pub impl[T] Size for Box[T] with size(self) { ... }` | 泛型 trait 實作；`impl` 後的 `[T]` 宣告型別參數。 |
| `#derive(Debug)` | 衍生實作會為欄位自動加上同樣的約束。 |

## 定義 trait {#traits}

| 範例 | 說明 |
|---|---|
| `trait T { method(Self) -> Int }` | 定義 trait；方法簽章**不寫 `fn`**，`Self` 指實作型別。 |
| `pub trait T { ... }` | 匯出 trait；預設只能在目前套件實作。 |
| `pub(open) trait T { ... }` | 允許**套件外**型別實作該 trait。 |
| `trait T { f(Self) -> Int; g(Self) -> String }` | 一個 trait 可宣告多個方法。 |
| `impl T for S with f(self) { ... }` | 實作**一個**方法；多個方法寫多個 `impl` 區塊。 |
| `pub impl T for S with f(self) { ... }` | 匯出實作，套件外泛型程式碼才能使用。 |
| `pub extend S with T::{f}` | 把 trait 方法提升為 `s.f()` 方法呼叫語法。 |
| `T::f(value)` | 明確限定呼叫，泛型上下文中常用。 |

```moonbit
pub trait Shape {
  area(Self) -> Double
  name(Self) -> String
}

pub(all) struct Circle {
  r : Double
}

pub impl Shape for Circle with area(self) {
  3.14159 * self.r * self.r
}

pub impl Shape for Circle with name(self) {
  "circle"
}

pub fn[T : Shape] describe(s : T) -> String {
  "\{T::name(s)}: \{T::area(s)}"
}

test "trait" {
  inspect(describe(Circle::{ r: 1.0 }).has_prefix("circle"), content="true")
}
```

## 運算子多載 {#operators}

| 語法 | trait 與方法 | 範例 |
|---|---|---|
| `a + b` | `Add::add` | `Vec(1, 2) + Vec(3, 4)` |
| `a - b` | `Sub::sub` | `a - b` |
| `a * b` | `Mul::mul` | `a * 2` |
| `a / b` | `Div::div` | `a / 2` |
| `a % b` | `Mod::mod` | `a % 2` |
| `-a` | `Neg::neg` | `-a` |
| `a == b` / `a != b` | `Eq::equal` / `not_equal` | `p == q` |
| `a < b` 等 | `Compare::compare` | `p < q` |
| `a & b` / `a \| b` / `a ^ b` | `BitAnd::land` / `BitOr::lor` / `BitXOr::lxor` | 位元運算 |
| `a << n` / `a >> n` | `Shl::shl` / `Shr::shr` | 移位 |
| `a[i]` | `at` | 索引讀取 |
| `a[i] = v` | `set` | 索引寫入 |

```moonbit
pub(all) struct Vec2(Int, Int)

pub impl Add for Vec2 with add(self, other) {
  Vec2(self.0 + other.0, self.1 + other.1)
}

test "operator" {
  let v = Vec2(1, 2) + Vec2(3, 4)
  inspect(v.0, content="4")
}
```

## 衍生 {#derive}

| 衍生 | 產生內容 |
|---|---|
| `#derive(Debug)` | 結構化除錯輸出，配合 `@debug.to_string` 與 `debug_inspect`。 |
| `#derive(Eq)` | `==` / `!=`，逐欄位比較。 |
| `#derive(Compare)` | `<`、`<=`、`>`、`>=`；列舉依宣告順序比較。 |
| `#derive(Hash)` | 可用於 `Map` / `Set` 的鍵。 |
| `#derive(Default)` | `Default::default()`；列舉要求恰好一個無參數建構子。 |
| `#derive(ToJson)` | 序列化為 JSON，配合 `@json.to_json`。 |
| `#derive(FromJson)` | 從 JSON 反序列化，配合 `@json.from_json`。 |
| `#derive(Arbitrary)` | 產生隨機值，用於屬性測試。 |

```moonbit
#derive(Debug, Eq, Compare, Hash, Default)
pub(all) struct Config {
  host : String
  port : Int
}

/// 衍生只產生實作；要讓方法可用，需明確提升。
pub extend Config with Debug::{to_repr}

test "derive" {
  let c : Config = Default::default()
  inspect(c.port, content="0")
  inspect(@debug.to_string(c), content="{ host: \"\", port: 0 }")
}
```

> **注意** {{bad}} —— `derive(...)` 寫在型別之後的舊語法已棄用 {{dep}}；請把 `#derive(...)` 放在宣告**之前**。`#derive(Show)` 同樣棄用，除錯請用 `Debug`。

> **注意** {{bad}} —— 衍生的 trait 方法**不會自動**出現在方法呼叫裡；需要 `pub extend Type with Trait::{method}` 才能在套件外使用 `value.method()`。
