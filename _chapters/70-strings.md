# 字符串与字符 {#strings}

`String` 是**不可变 UTF-16** 序列；`StringView` 是它的零拷贝切片。索引返回 code unit，按字符操作要用专门的方法。

## 字面量与插值 {#literals}

| 示例 | 说明 |
|---|---|
| `"hello"` | 字符串字面量。 |
| `"line\nbreak"` | 转义：`\n`、`\t`、`\\`、`\"`、`\u{1F600}`。 |
| `"Hello, \{name}!"` | **插值**：`\{表达式}` 调用 `Show` 渲染。 |
| `"x = \{x + 1}"` | 插值里可写简单表达式。 |
| `"\{p}"` {{bad}} | 插值中不能出现字符串字面量与引号，先取出变量再插值。 |
| `'a'` / `'\n'` / `'中'` | 字符字面量；`Char` 是 Unicode 标量值。 |
| `b"abc"` | 字节串字面量，类型 `Bytes`。 |
| `#\|第一行`<br>`#\|第二行` | 多行字符串：每行以 `#\|` 开头，保留换行。 |

```moonbit
test "interpolation" {
  let name = "MoonBit"
  let version = 1
  inspect("Hello, \{name} v\{version}", content="Hello, MoonBit v1")
}
```

## 索引与切片 {#index}

| 示例 | 说明 |
|---|---|
| `s.length()` | **code unit** 数量（UTF-16）。 |
| `s.char_length()` | Unicode 字符数量；emoji 计为 1。 |
| `s.code_units()` | 取得 `ArrayView[UInt16]`。 |
| `s[i]` | 返回第 i 个 code unit（`UInt16`），越界 panic。 |
| `s.get(i)` | 返回 `UInt16?`，越界为 `None`。 |
| `s.get_char(i)` | 返回 `Char?`；按 code unit 定位。 |
| `s.at(i)` | 与 `s[i]` 相同，返回 `UInt16`。 |
| `s[a:b]` | 切片，得到 `StringView`；边界会被调整到合法位置。 |
| `s.get_view(start=, end=)` | 安全切片，返回 `StringView?`。 |
| `s[:]` | 整体视图 `StringView`，零拷贝。 |
| `v.to_owned()` | `StringView` → 独立 `String`。 |
| `s.to_string_view()` | `String` → `StringView`。 |

## 查找与变换 {#transform}

| 示例 | 说明 |
|---|---|
| `s.contains("Moon")` | 是否包含子串。 |
| `s.has_prefix("He")` / `s.has_suffix("!")` | 前缀 / 后缀判断。 |
| `s.find("Moon")` | 首次出现位置，返回 `Int?`。 |
| `s.split(",")` | 按分隔符切分，返回 `Iter[StringView]`。 |
| `s.split(",").collect()` | 收集成 `Array[StringView]`。 |
| `s.trim()` | 去掉首尾空白，返回 `StringView`。 |
| `s.trim(chars="ab")` | 去掉首尾指定字符集合。 |
| `s.to_upper()` / `s.to_lower()` | 大小写转换，返回新 `String`。 |
| `s.replace(old="a", new="b")` | 替换**首个**匹配。 |
| `s.replace_all(old="a", new="b")` | 替换全部匹配。 |
| `s.repeat(3)` | 重复拼接。 |
| `s.pad_start(8, '0')` / `s.pad_end(8, ' ')` | 左 / 右填充到指定长度。 |
| `s.rev()` | 反转字符顺序。 |
| `s.is_empty()` | 是否为空串。 |
| `s.escape()` | 转义为可嵌入源码的形式。 |
| `s.to_array()` | 转成 `Array[Char]`。 |
| `String::from_array(chars)` | 从 `ArrayView[Char]` 构造。 |
| `String::from_iter(iter)` | 从字符迭代器构造。 |
| `names.join(",")` | `Array[String]` 拼接为字符串。 |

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

## 构建字符串 {#build}

| 示例 | 说明 |
|---|---|
| `StringBuilder()` | 创建构建器；不要用已弃用的 `StringBuilder::new()`。 |
| `sb.write_string("abc")` | 追加字符串。 |
| `sb.write_char('x')` | 追加字符。 |
| `sb.write_object(value)` | 用 `Show` 追加任意值。 |
| `sb.to_string()` | 取出结果。 |
| `sb.reset()` | 清空，可复用。 |
| `"a" + "b"` | 少量拼接可直接用 `+`；循环中请用 `StringBuilder`。 |

```moonbit
test "builder" {
  let sb = StringBuilder()
  sb.write_string("count = ")
  sb.write_object(3)
  inspect(sb.to_string(), content="count = 3")
}
```

## 解析 {#parse}

| 示例 | 说明 |
|---|---|
| `@string.parse_int("42")` | 解析 `Int`，失败时 `raise`。 |
| `@string.parse_int("ff", radix=16)` | 指定进制。 |
| `@string.parse_double("3.5")` | 解析 `Double`。 |
| `@string.parse_bool("true")` | 解析 `Bool`。 |
| `@string.parse_int("42") catch { _ => 0 }` | 解析失败给默认值。 |
| `@string.parse_int("42") catch { _ => 0 } noraise { v => v }` | 分别处理成功与失败。 |

```moonbit
test "parse" {
  let n = @string.parse_int("42") catch { _ => 0 }
  inspect(n, content="42")
  let d = @string.parse_double("3.5") catch { _ => 0.0 }
  inspect(d, content="3.5")
}
```

> **注意** {{bad}} — `String` 的 `length()` 是 code unit 数，不是肉眼看到的字符数。截断用户输入时用 `char_length()` 与 `get_view`，避免把 emoji 切成半个代理对。

> **性能** — 循环里反复 `s = s + piece` 会不断分配；改用 `StringBuilder`，或先把片段收集到 `Array[String]` 再 `join`。
