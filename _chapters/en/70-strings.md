# Strings and characters {#strings}

`String` is an **immutable UTF-16** sequence; `StringView` is its zero-copy slice. Indexing returns code units, so character-based operations need dedicated methods.

## Literals and interpolation {#literals}

| Example | Description |
|---|---|
| `"hello"` | String literal. |
| `"line\nbreak"` | Escapes: `\n`, `\t`, `\\`, `\"`, `\u{1F600}`. |
| `"Hello, \{name}!"` | **Interpolation**: `\{表达式}` renders via `Show`. |
| `"x = \{x + 1}"` | Simple expressions are allowed in interpolation. |
| `"\{p}"` {{bad}} | String literals and quotes cannot appear in interpolation; extract a variable first, then interpolate. |
| `'a'` / `'\n'` / `'中'` | Character literal; `Char` is a Unicode scalar value. |
| `b"abc"` | Byte-string literal, type `Bytes`. |
| `#\|第一行`<br>`#\|第二行` | Multiline string: each line starts with `#\|`, preserving newlines. |

```moonbit
test "interpolation" {
  let name = "MoonBit"
  let version = 1
  inspect("Hello, \{name} v\{version}", content="Hello, MoonBit v1")
}
```

## Indexing and slicing {#index}

| Example | Description |
|---|---|
| `s.length()` | Number of **code units** (UTF-16). |
| `s.char_length()` | Number of Unicode characters; an emoji counts as 1. |
| `s.code_units()` | Get an `ArrayView[UInt16]`. |
| `s[i]` | Return the i-th code unit (`UInt16`); panics out of bounds. |
| `s.get(i)` | Return `UInt16?`; out of bounds gives `None`. |
| `s.get_char(i)` | Return `Char?`; indexed by code unit. |
| `s.at(i)` | Same as `s[i]`; returns `UInt16`. |
| `s[a:b]` | Slice to a `StringView`; bounds are clamped to valid positions. |
| `s.get_view(start=, end=)` | Safe slice, returns `StringView?`. |
| `s[:]` | Full view `StringView`, zero-copy. |
| `v.to_owned()` | `StringView` → owned `String`. |
| `s.to_string_view()` | `String` → `StringView`. |

## Searching and transforming {#transform}

| Example | Description |
|---|---|
| `s.contains("Moon")` | Whether it contains the substring. |
| `s.has_prefix("He")` / `s.has_suffix("!")` | Prefix / suffix test. |
| `s.find("Moon")` | Position of the first occurrence, returns `Int?`. |
| `s.split(",")` | Split by a delimiter, returns `Iter[StringView]`. |
| `s.split(",").collect()` | Collect into `Array[StringView]`. |
| `s.trim()` | Trim leading and trailing whitespace, returns `StringView`. |
| `s.trim(chars="ab")` | Trim the given set of characters from both ends. |
| `s.to_upper()` / `s.to_lower()` | Case conversion, returns a new `String`. |
| `s.replace(old="a", new="b")` | Replace the **first** match. |
| `s.replace_all(old="a", new="b")` | Replace all matches. |
| `s.repeat(3)` | Repeat and concatenate. |
| `s.pad_start(8, '0')` / `s.pad_end(8, ' ')` | Pad left / right to a given length. |
| `s.rev()` | Reverse the character order. |
| `s.is_empty()` | Whether it is an empty string. |
| `s.escape()` | Escape into a form embeddable in source code. |
| `s.to_array()` | Convert to `Array[Char]`. |
| `String::from_array(chars)` | Construct from `ArrayView[Char]`. |
| `String::from_iter(iter)` | Construct from a character iterator. |
| `names.join(",")` | Join `Array[String]` into a string. |

```moonbit
test "string ops" {
  let s = "  Hello, MoonBit  "
  let t = s.trim()
  inspect(t, content="Hello, MoonBit")
  inspect(t.to_upper(), content="HELLO, MOONBIT")
  inspect(t.replace(old="MoonBit", new="World"), content="Hello, World")
  inspect(t.has_prefix("Hello"), content="true")
  inspect(t[7:11], content="Moon")
  inspect(t.split(", ").collect().length(), content="2")
}
```

## Building strings {#build}

| Example | Description |
|---|---|
| `StringBuilder()` | Create a builder; do not use the deprecated `StringBuilder::new()`. |
| `sb.write_string("abc")` | Append a string. |
| `sb.write_char('x')` | Append a character. |
| `sb.write_object(value)` | Append any value via `Show`. |
| `sb.to_string()` | Get the result. |
| `sb.reset()` | Clear it for reuse. |
| `"a" + "b"` | For a few concatenations use `+` directly; in loops use `StringBuilder`. |

```moonbit
test "builder" {
  let sb = StringBuilder()
  sb.write_string("count = ")
  sb.write_object(3)
  inspect(sb.to_string(), content="count = 3")
}
```

## Parsing {#parse}

| Example | Description |
|---|---|
| `@string.parse_int("42")` | Parse an `Int`; raises on failure. |
| `@string.parse_int("ff", radix=16)` | Specify the radix. |
| `@string.parse_double("3.5")` | Parse a `Double`. |
| `@string.parse_bool("true")` | Parse a `Bool`. |
| `@string.parse_int("42") catch { _ => 0 }` | Provide a default on parse failure. |
| `@string.parse_int("42") catch { _ => 0 } noraise { v => v }` | Handle success and failure separately. |

```moonbit
test "parse" {
  let n = @string.parse_int("42") catch { _ => 0 }
  inspect(n, content="42")
  let d = @string.parse_double("3.5") catch { _ => 0.0 }
  inspect(d, content="3.5")
}
```

> **Note** {{bad}} — `String`'s `length()` is the number of code units, not the number of visible characters. When truncating user input, use `char_length()` and `get_view` to avoid cutting an emoji in half a surrogate pair.

> **Performance** — Repeatedly doing `s = s + piece` in a loop allocates constantly; switch to `StringBuilder`, or collect the pieces into `Array[String]` first and then `join`.
