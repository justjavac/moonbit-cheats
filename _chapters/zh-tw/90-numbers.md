# 數字與轉換 {#numbers}

MoonBit 的整數字面量依**目標型別**多載：同一個 `1` 可以賦給 `Int`、`Int64`、`Byte`、`Double`。

## 型別與字面量 {#number-literals}

| 範例 | 說明 |
|---|---|
| `42` | 十進位整數；型別由上下文決定，預設 `Int`。 |
| `1_000_000` | 底線分隔，提升可讀性。 |
| `0xFF` / `0b1010` | 十六進位 / 二進位字面量。 |
| `1.5` / `1.5e3` / `1.5e-3` | 浮點字面量；預設 `Double`。 |
| `let x : Int64 = 1` | 明確標註目標型別。 |
| `let b : Byte = 3` | 位元組字面量；`b"abc"` 是位元組字串。 |
| `'A'` | 字元字面量；`'A'.to_int()` 得 65。 |
| `true` / `false` | 布林字面量。 |

| 型別 | 寬度 | 說明 |
|---|---|---|
| `Int` | 32 位元有號 | `Int32` 的別名，最常用。 |
| `Int64` / `UInt64` | 64 位元 | 大整數、時間戳記。 |
| `UInt` | 32 位元無號 | `UInt32` 的別名。 |
| `Int16` / `UInt16` | 16 位元 | 與 `String` 的 code unit 對應。 |
| `Byte` | 8 位元無號 | 位元組緩衝區、二進位協定。 |
| `Double` / `Float` | 64 / 32 位元浮點 | 預設浮點型別是 `Double`。 |

## 運算 {#number-operators}

| 範例 | 說明 |
|---|---|
| `a + b` / `a - b` / `a * b` / `a / b` / `a % b` | 算術運算；整數除法**向零截斷**。 |
| `-7 / 2 == -3` | 截斷而非向下取整。 |
| `-7 % 2 == -1` | 餘數符號跟隨被除數。 |
| `a & b` / `a \| b` / `a ^ b` | 位元且 / 或 / 互斥或。 |
| `a << n` / `a >> n` | 左移 / 右移。 |
| `a == b` / `a != b` | 相等比較。 |
| `a < b` / `a <= b` / `a > b` / `a >= b` | 大小比較。 |
| `a && b` / `a \|\| b` / `!a` | 邏輯且 / 或 / 非（短路）。 |

## 轉換 {#conversions}

| 範例 | 說明 |
|---|---|
| `i.to_int64()` | `Int` → `Int64`。 |
| `i.to_double()` | 整數 → `Double`。 |
| `i.reinterpret_as_uint()` | 有號 → 無號（按位重新解釋）。 |
| `i.to_uint()` {{dep}} | 舊寫法，請改用 `reinterpret_as_uint()`。 |
| `d.to_int()` | `Double` → `Int`，**截斷**小數部分。 |
| `d.to_int64()` | `Double` → `Int64`。 |
| `b.to_int()` | `Byte` → `Int`。 |
| `f.to_double()` | `Float` → `Double`。 |
| `c.to_int()` | `Char` → Unicode 碼點。 |
| `(66).to_char()` | 碼點 → `Char?`；越界回傳 `None`。 |
| `i.to_string()` | 轉字串。 |
| `i.to_string(radix=16)` | 指定進位輸出；注意字面量呼叫要加括號：`(42).to_string(radix=16)`。 |
| `@string.parse_int("42")` | 字串 → 整數，失敗 `raise`。 |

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

## 數學 {#math}

| 範例 | 說明 |
|---|---|
| `(-3).abs()` 或 `Int::abs(-3)` | 絕對值。 |
| `d.sqrt()` | 平方根。 |
| `@math.pow(2.0, 10.0)` | 次方運算；`d.pow()` 已棄用，改用 `@math.pow`。 |
| `d.floor()` / `d.ceil()` / `d.round()` | 向下 / 向上取整、四捨五入。 |
| `@math.trunc(d)` | 截斷小數部分。 |
| `@math.sin(x)` / `@math.cos(x)` / `@math.tan(x)` | 三角函式。 |
| `@math.ln(x)` / `@math.log2(x)` / `@math.log10(x)` | 對數。 |
| `@math.exp(x)` | 指數函式。 |
| `@math.hypot(x, y)` | 直角三角形斜邊。 |
| `Float` 版本 | 上述函式多有 `f` 後綴版本，如 `@math.sinf`、`@math.cosf`、`@math.powf`。 |

```moonbit
test "math" {
  inspect(9.0.sqrt(), content="3")
  inspect(@math.pow(2.0, 10.0), content="1024")
  inspect(3.7.floor(), content="3")
  inspect(3.7.ceil(), content="4")
  inspect(3.5.round(), content="4")
}
```

> **注意** {{bad}} —— 浮點比較不要寫 `a == b`；用差值閾值：`(a - b).abs() < 1e-9`。NaN 與任何值（包括自身）都不相等。

> **效能** —— 整數運算預設 32 位元；需要大範圍計數（位元組數、時間戳記）時明確用 `Int64` / `UInt64`，避免溢位後再排查。
