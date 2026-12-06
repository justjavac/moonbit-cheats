# Numbers and conversions {#numbers}

MoonBit integer literals are overloaded by **target type**: the same `1` can be assigned to `Int`, `Int64`, `Byte`, or `Double`.

## Types and literals {#number-literals}

| Example | Description |
|---|---|
| `42` | Decimal integer; the type is determined by context, defaulting to `Int`. |
| `1_000_000` | Underscore separators for readability. |
| `0xFF` / `0b1010` | Hexadecimal / binary literal. |
| `1.5` / `1.5e3` / `1.5e-3` | Floating-point literal; defaults to `Double`. |
| `let x : Int64 = 1` | Explicitly annotate the target type. |
| `let b : Byte = 3` | Byte literal; `b"abc"` is a byte string. |
| `'A'` | Character literal; `'A'.to_int()` gives 65. |
| `true` / `false` | Boolean literal. |

| Type | Width | Description |
|---|---|---|
| `Int` | 32-bit signed | Alias of `Int32`, the most common. |
| `Int64` / `UInt64` | 64-bit | Large integers, timestamps. |
| `UInt` | 32-bit unsigned | Alias of `UInt32`. |
| `Int16` / `UInt16` | 16-bit | Corresponds to a `String` code unit. |
| `Byte` | 8-bit unsigned | Byte buffers, binary protocols. |
| `Double` / `Float` | 64 / 32-bit float | The default float type is `Double`. |

## Operations {#number-operators}

| Example | Description |
|---|---|
| `a + b` / `a - b` / `a * b` / `a / b` / `a % b` | Arithmetic; integer division **truncates toward zero**. |
| `-7 / 2 == -3` | Truncation, not floor. |
| `-7 % 2 == -1` | The remainder sign follows the dividend. |
| `a & b` / `a \| b` / `a ^ b` | Bitwise AND / OR / XOR. |
| `a << n` / `a >> n` | Left shift / right shift. |
| `a == b` / `a != b` | Equality comparison. |
| `a < b` / `a <= b` / `a > b` / `a >= b` | Ordering comparison. |
| `a && b` / `a \|\| b` / `!a` | Logical AND / OR / NOT (short-circuit). |

## Conversions {#conversions}

| Example | Description |
|---|---|
| `i.to_int64()` | `Int` → `Int64`. |
| `i.to_double()` | Integer → `Double`. |
| `i.reinterpret_as_uint()` | Signed → unsigned (bitwise reinterpretation). |
| `i.to_uint()` {{dep}} | Old spelling; use `reinterpret_as_uint()` instead. |
| `d.to_int()` | `Double` → `Int`, **truncating** the fractional part. |
| `d.to_int64()` | `Double` → `Int64`. |
| `b.to_int()` | `Byte` → `Int`. |
| `f.to_double()` | `Float` → `Double`. |
| `c.to_int()` | `Char` → Unicode code point. |
| `(66).to_char()` | Code point → `Char?`; `None` when out of range. |
| `i.to_string()` | Convert to a string. |
| `i.to_string(radix=16)` | Output in a given radix; note that literal calls need parentheses: `(42).to_string(radix=16)`. |
| `@string.parse_int("42")` | String → integer; raises on failure. |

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

## Math {#math}

| Example | Description |
|---|---|
| `(-3).abs()` or `Int::abs(-3)` | Absolute value. |
| `d.sqrt()` | Square root. |
| `@math.pow(2.0, 10.0)` | Exponentiation; `d.pow()` is deprecated, use `@math.pow`. |
| `d.floor()` / `d.ceil()` / `d.round()` | Round down / up, and round to nearest. |
| `@math.trunc(d)` | Truncate the fractional part. |
| `@math.sin(x)` / `@math.cos(x)` / `@math.tan(x)` | Trigonometric functions. |
| `@math.ln(x)` / `@math.log2(x)` / `@math.log10(x)` | Logarithms. |
| `@math.exp(x)` | Exponential function. |
| `@math.hypot(x, y)` | Hypotenuse of a right triangle. |
| `Float` versions | Most of the functions above have `f`-suffixed versions, such as `@math.sinf`, `@math.cosf`, `@math.powf`. |

```moonbit
test "math" {
  inspect(9.0.sqrt(), content="3")
  inspect(@math.pow(2.0, 10.0), content="1024")
  inspect(3.7.floor(), content="3")
  inspect(3.7.ceil(), content="4")
  inspect(3.5.round(), content="4")
}
```

> **Note** {{bad}} — Do not compare floats with `a == b`; use a difference threshold: `(a - b).abs() < 1e-9`. NaN is not equal to any value, including itself.

> **Performance** — Integer arithmetic defaults to 32 bits; for large-range counting (byte counts, timestamps), use `Int64` / `UInt64` explicitly to avoid debugging overflows after the fact.
