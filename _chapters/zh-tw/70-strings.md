# 字串與字元 {#strings}

`String` 是**不可變 UTF-16** 序列；`StringView` 是它的零複製切片。索引回傳 code unit，按字元操作要用專門的方法。

## 字面量與插值 {#literals}

| 範例 | 說明 |
|---|---|
| `"hello"` | 字串字面量。 |
| `"line\nbreak"` | 轉義：`\n`、`\t`、`\\`、`\"`、`\u{1F600}`。 |
| `"Hello, \{name}!"` | **插值**：`\{表达式}` 呼叫 `Show` 算繪。 |
| `"x = \{x + 1}"` | 插值裡可寫簡單運算式。 |
| `"\{p}"` {{bad}} | 插值中不能出現字串字面量與引號，先取出變數再插值。 |
| `'a'` / `'\n'` / `'中'` | 字元字面量；`Char` 是 Unicode 純量值。 |
| `b"abc"` | 位元組字串字面量，型別 `Bytes`。 |
| `#\|第一行`<br>`#\|第二行` | 多行字串：每行以 `#\|` 開頭，保留換行。 |

```moonbit
test "interpolation" {
  let name = "MoonBit"
  let version = 1
  inspect("Hello, \{name} v\{version}", content="Hello, MoonBit v1")
}
```

## 索引與切片 {#index}

| 範例 | 說明 |
|---|---|
| `s.length()` | **code unit** 數量（UTF-16）。 |
| `s.char_length()` | Unicode 字元數量；emoji 計為 1。 |
| `s.code_units()` | 取得 `ArrayView[UInt16]`。 |
| `s[i]` | 回傳第 i 個 code unit（`UInt16`），越界 panic。 |
| `s.get(i)` | 回傳 `UInt16?`，越界為 `None`。 |
| `s.get_char(i)` | 回傳 `Char?`；按 code unit 定位。 |
| `s.at(i)` | 與 `s[i]` 相同，回傳 `UInt16`。 |
| `s[a:b]` | 切片，得到 `StringView`；邊界會被調整到合法位置。 |
| `s.get_view(start=, end=)` | 安全切片，回傳 `StringView?`。 |
| `s[:]` | 整體視圖 `StringView`，零複製。 |
| `v.to_owned()` | `StringView` → 獨立 `String`。 |
| `s.to_string_view()` | `String` → `StringView`。 |

## 查找與變換 {#transform}

| 範例 | 說明 |
|---|---|
| `s.contains("Moon")` | 是否包含子字串。 |
| `s.has_prefix("He")` / `s.has_suffix("!")` | 前綴 / 後綴判斷。 |
| `s.find("Moon")` | 首次出現位置，回傳 `Int?`。 |
| `s.split(",")` | 依分隔符切分，回傳 `Iter[StringView]`。 |
| `s.split(",").collect()` | 收集成 `Array[StringView]`。 |
| `s.trim()` | 去掉首尾空白，回傳 `StringView`。 |
| `s.trim(chars="ab")` | 去掉首尾指定字元集合。 |
| `s.to_upper()` / `s.to_lower()` | 大小寫轉換，回傳新 `String`。 |
| `s.replace(old="a", new="b")` | 替換**首個**匹配。 |
| `s.replace_all(old="a", new="b")` | 替換全部匹配。 |
| `s.repeat(3)` | 重複串接。 |
| `s.pad_start(8, '0')` / `s.pad_end(8, ' ')` | 左 / 右填充到指定長度。 |
| `s.rev()` | 反轉字元順序。 |
| `s.is_empty()` | 是否為空字串。 |
| `s.escape()` | 轉義為可嵌入原始碼的形式。 |
| `s.to_array()` | 轉成 `Array[Char]`。 |
| `String::from_array(chars)` | 從 `ArrayView[Char]` 建構。 |
| `String::from_iter(iter)` | 從字元迭代器建構。 |
| `names.join(",")` | `Array[String]` 串接為字串。 |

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

## 建構字串 {#build}

| 範例 | 說明 |
|---|---|
| `StringBuilder()` | 建立建構器；不要用已棄用的 `StringBuilder::new()`。 |
| `sb.write_string("abc")` | 追加字串。 |
| `sb.write_char('x')` | 追加字元。 |
| `sb.write_object(value)` | 用 `Show` 追加任意值。 |
| `sb.to_string()` | 取出結果。 |
| `sb.reset()` | 清空，可重複使用。 |
| `"a" + "b"` | 少量串接可直接用 `+`；迴圈中請用 `StringBuilder`。 |

```moonbit
test "builder" {
  let sb = StringBuilder()
  sb.write_string("count = ")
  sb.write_object(3)
  inspect(sb.to_string(), content="count = 3")
}
```

## 解析 {#parse}

| 範例 | 說明 |
|---|---|
| `@string.parse_int("42")` | 解析 `Int`，失敗時 `raise`。 |
| `@string.parse_int("ff", radix=16)` | 指定進位。 |
| `@string.parse_double("3.5")` | 解析 `Double`。 |
| `@string.parse_bool("true")` | 解析 `Bool`。 |
| `@string.parse_int("42") catch { _ => 0 }` | 解析失敗給預設值。 |
| `@string.parse_int("42") catch { _ => 0 } noraise { v => v }` | 分別處理成功與失敗。 |

```moonbit
test "parse" {
  let n = @string.parse_int("42") catch { _ => 0 }
  inspect(n, content="42")
  let d = @string.parse_double("3.5") catch { _ => 0.0 }
  inspect(d, content="3.5")
}
```

> **注意** {{bad}} —— `String` 的 `length()` 是 code unit 數，不是肉眼看到的字元數。截斷使用者輸入時用 `char_length()` 與 `get_view`，避免把 emoji 切成半個代理對。

> **效能** —— 迴圈裡反覆 `s = s + piece` 會不斷配置；改用 `StringBuilder`，或先把片段收集到 `Array[String]` 再 `join`。
