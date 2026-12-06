# 数字与转换 {#numbers}

MoonBit 的整数字面量按**目标类型**重载：同一个 `1` 可以赋给 `Int`、`Int64`、`Byte`、`Double`。

## 类型与字面量 {#number-literals}

| 示例 | 说明 |
|---|---|
| `42` | 十进制整数；类型由上下文决定，默认 `Int`。 |
| `1_000_000` | 下划线分隔，提升可读性。 |
| `0xFF` / `0b1010` | 十六进制 / 二进制字面量。 |
| `1.5` / `1.5e3` / `1.5e-3` | 浮点字面量；默认 `Double`。 |
| `let x : Int64 = 1` | 显式标注目标类型。 |
| `let b : Byte = 3` | 字节字面量；`b"abc"` 是字节串。 |
| `'A'` | 字符字面量；`'A'.to_int()` 得 65。 |
| `true` / `false` | 布尔字面量。 |

| 类型 | 宽度 | 说明 |
|---|---|---|
| `Int` | 32 位有符号 | `Int32` 的别名，最常用。 |
| `Int64` / `UInt64` | 64 位 | 大整数、时间戳。 |
| `UInt` | 32 位无符号 | `UInt32` 的别名。 |
| `Int16` / `UInt16` | 16 位 | 与 `String` 的 code unit 对应。 |
| `Byte` | 8 位无符号 | 字节缓冲、二进制协议。 |
| `Double` / `Float` | 64 / 32 位浮点 | 默认浮点类型是 `Double`。 |

## 运算 {#number-operators}

| 示例 | 说明 |
|---|---|
| `a + b` / `a - b` / `a * b` / `a / b` / `a % b` | 算术运算；整数除法**向零截断**。 |
| `-7 / 2 == -3` | 截断而非向下取整。 |
| `-7 % 2 == -1` | 余数符号跟随被除数。 |
| `a & b` / `a \| b` / `a ^ b` | 按位与 / 或 / 异或。 |
| `a << n` / `a >> n` | 左移 / 右移。 |
| `a == b` / `a != b` | 相等比较。 |
| `a < b` / `a <= b` / `a > b` / `a >= b` | 大小比较。 |
| `a && b` / `a \|\| b` / `!a` | 逻辑与 / 或 / 非（短路）。 |

## 转换 {#conversions}

| 示例 | 说明 |
|---|---|
| `i.to_int64()` | `Int` → `Int64`。 |
| `i.to_double()` | 整数 → `Double`。 |
| `i.reinterpret_as_uint()` | 有符号 → 无符号（按位重解释）。 |
| `i.to_uint()` {{dep}} | 旧写法，改用 `reinterpret_as_uint()`。 |
| `d.to_int()` | `Double` → `Int`，**截断**小数部分。 |
| `d.to_int64()` | `Double` → `Int64`。 |
| `b.to_int()` | `Byte` → `Int`。 |
| `f.to_double()` | `Float` → `Double`。 |
| `c.to_int()` | `Char` → Unicode 码点。 |
| `(66).to_char()` | 码点 → `Char?`；越界返回 `None`。 |
| `i.to_string()` | 转字符串。 |
| `i.to_string(radix=16)` | 指定进制输出；注意字面量调用要加括号：`(42).to_string(radix=16)`。 |
| `@string.parse_int("42")` | 字符串 → 整数，失败 `raise`。 |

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

| 示例 | 说明 |
|---|---|
| `(-3).abs()` 或 `Int::abs(-3)` | 绝对值。 |
| `d.sqrt()` | 平方根。 |
| `@math.pow(2.0, 10.0)` | 幂运算；`d.pow()` 已弃用，改用 `@math.pow`。 |
| `d.floor()` / `d.ceil()` / `d.round()` | 向下 / 向上取整、四舍五入。 |
| `@math.trunc(d)` | 截断小数部分。 |
| `@math.sin(x)` / `@math.cos(x)` / `@math.tan(x)` | 三角函数。 |
| `@math.ln(x)` / `@math.log2(x)` / `@math.log10(x)` | 对数。 |
| `@math.exp(x)` | 指数函数。 |
| `@math.hypot(x, y)` | 直角三角形斜边。 |
| `Float` 版本 | 上述函数多有 `f` 后缀版本，如 `@math.sinf`、`@math.cosf`、`@math.powf`。 |

```moonbit
test "math" {
  inspect(9.0.sqrt(), content="3")
  inspect(@math.pow(2.0, 10.0), content="1024")
  inspect(3.7.floor(), content="3")
  inspect(3.7.ceil(), content="4")
  inspect(3.5.round(), content="4")
}
```

> **注意** {{bad}} — 浮点比较不要写 `a == b`；用差值阈值：`(a - b).abs() < 1e-9`。NaN 与任何值（包括自身）都不相等。

> **性能** — 整数运算默认 32 位；需要大范围计数（字节数、时间戳）时显式用 `Int64` / `UInt64`，避免溢出后再排查。
