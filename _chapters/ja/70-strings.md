# 文字列と文字 {#strings}

`String` は**不変 UTF-16** のシーケンスで、`StringView` はそのゼロコピーなスライスです。インデックスは code unit を返すため、文字単位で操作するには専用のメソッドを使います。

## リテラルと補間 {#literals}

| 例 | 説明 |
|---|---|
| `"hello"` | 文字列リテラル。 |
| `"line\nbreak"` | エスケープ：`\n`、`\t`、`\\`、`\"`、`\u{1F600}`。 |
| `"Hello, \{name}!"` | **補間**。`\{表达式}` は `Show` を呼び出して描画する。 |
| `"x = \{x + 1}"` | 補間の中に簡単な式を書ける。 |
| `"\{p}"` {{bad}} | 補間の中に文字列リテラルと引用符は書けない。先に変数へ取り出してから補間する。 |
| `'a'` / `'\n'` / `'中'` | 文字リテラル。`Char` は Unicode スカラー値。 |
| `b"abc"` | バイト列リテラル。型は `Bytes`。 |
| `#\|第一行`<br>`#\|第二行` | 複数行文字列。各行を `#\|` で始め、改行は保持される。 |

```moonbit
test "interpolation" {
  let name = "MoonBit"
  let version = 1
  inspect("Hello, \{name} v\{version}", content="Hello, MoonBit v1")
}
```

## インデックスとスライス {#index}

| 例 | 説明 |
|---|---|
| `s.length()` | **code unit** の数（UTF-16）。 |
| `s.char_length()` | Unicode 文字の数。emoji は 1 と数える。 |
| `s.code_units()` | `ArrayView[UInt16]` を取得。 |
| `s[i]` | i 番目の code unit（`UInt16`）を返す。範囲外は panic。 |
| `s.get(i)` | `UInt16?` を返す。範囲外は `None`。 |
| `s.get_char(i)` | `Char?` を返す。code unit 単位で位置を指定する。 |
| `s.at(i)` | `s[i]` と同じ。`UInt16` を返す。 |
| `s[a:b]` | スライス。`StringView` を返す。境界は正当な位置に調整される。 |
| `s.get_view(start=, end=)` | 安全なスライス。`StringView?` を返す。 |
| `s[:]` | 全体のビュー `StringView`。ゼロコピー。 |
| `v.to_owned()` | `StringView` → 独立した `String`。 |
| `s.to_string_view()` | `String` → `StringView`。 |

## 検索と変換 {#transform}

| 例 | 説明 |
|---|---|
| `s.contains("Moon")` | 部分文字列を含むか。 |
| `s.has_prefix("He")` / `s.has_suffix("!")` | 前置 / 後置の判定。 |
| `s.find("Moon")` | 最初に現れる位置。`Int?` を返す。 |
| `s.split(",")` | 区切り文字で分割。`Iter[StringView]` を返す。 |
| `s.split(",").collect()` | `Array[StringView]` に収集。 |
| `s.trim()` | 前後の空白を除去。`StringView` を返す。 |
| `s.trim(chars="ab")` | 前後から指定した文字集合を除去。 |
| `s.to_upper()` / `s.to_lower()` | 大文字小文字変換。新しい `String` を返す。 |
| `s.replace(old="a", new="b")` | **最初の**一致を置換。 |
| `s.replace_all(old="a", new="b")` | すべての一致を置換。 |
| `s.repeat(3)` | 繰り返し連結。 |
| `s.pad_start(8, '0')` / `s.pad_end(8, ' ')` | 指定した長さまで左 / 右を埋める。 |
| `s.rev()` | 文字の順序を反転。 |
| `s.is_empty()` | 空文字列かどうか。 |
| `s.escape()` | ソースに埋め込める形にエスケープ。 |
| `s.to_array()` | `Array[Char]` に変換。 |
| `String::from_array(chars)` | `ArrayView[Char]` から構築。 |
| `String::from_iter(iter)` | 文字イテレータから構築。 |
| `names.join(",")` | `Array[String]` を文字列に連結。 |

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

## 文字列を構築する {#build}

| 例 | 説明 |
|---|---|
| `StringBuilder()` | ビルダを作成。非推奨の `StringBuilder::new()` は使わない。 |
| `sb.write_string("abc")` | 文字列を追加。 |
| `sb.write_char('x')` | 文字を追加。 |
| `sb.write_object(value)` | `Show` で任意の値を追加。 |
| `sb.to_string()` | 結果を取り出す。 |
| `sb.reset()` | クリアして再利用。 |
| `"a" + "b"` | 少量の連結は `+` でよい。ループ内では `StringBuilder` を使う。 |

```moonbit
test "builder" {
  let sb = StringBuilder()
  sb.write_string("count = ")
  sb.write_object(3)
  inspect(sb.to_string(), content="count = 3")
}
```

## パース {#parse}

| 例 | 説明 |
|---|---|
| `@string.parse_int("42")` | `Int` をパース。失敗時は `raise`。 |
| `@string.parse_int("ff", radix=16)` | 基数を指定。 |
| `@string.parse_double("3.5")` | `Double` をパース。 |
| `@string.parse_bool("true")` | `Bool` をパース。 |
| `@string.parse_int("42") catch { _ => 0 }` | パース失敗時にデフォルト値を与える。 |
| `@string.parse_int("42") catch { _ => 0 } noraise { v => v }` | 成功と失敗を別々に処理する。 |

```moonbit
test "parse" {
  let n = @string.parse_int("42") catch { _ => 0 }
  inspect(n, content="42")
  let d = @string.parse_double("3.5") catch { _ => 0.0 }
  inspect(d, content="3.5")
}
```

> **注意** {{bad}} — `String` の `length()` は code unit 数であり、目に見える文字数ではありません。ユーザ入力の切り詰めには `char_length()` と `get_view` を使い、emoji を半分のサロゲートペアに切らないようにしてください。

> **性能** — ループ内で `s = s + piece` を繰り返すと毎回割り当てが発生します。`StringBuilder` に変えるか、断片を `Array[String]` に集めてから `join` してください。
