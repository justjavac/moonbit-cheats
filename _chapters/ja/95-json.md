# JSON {#json}

JSON サポートは 2 層に分かれます。`#derive(ToJson, FromJson)` が型レベルのシリアライズを担い、`@json.Json` が動的なツリー操作を提供します。

## 型レベルのシリアライズ {#derive-json}

| 例 | 説明 |
|---|---|
| `#derive(ToJson)` | 構造体 / enum のシリアライズ実装を生成。 |
| `#derive(FromJson)` | デシリアライズ実装を生成。 |
| `#derive(ToJson, FromJson, Eq)` | まとめて派生。往復テストが楽になる。 |
| `@json.to_json(value)` | 任意の `ToJson` 値 → `Json`。 |
| `json.stringify()` | `Json` → コンパクトな文字列。 |
| `json.stringify(indent=2)` | インデント付きの整形出力。 |
| `@json.parse(text)` | 文字列 → `Json`。失敗時は `raise ParseError`。 |
| `@json.from_json(json)` | `Json` → 具体的な型。失敗時は `raise JsonDecodeError`。 |
| `@json.valid(text)` | 正しい JSON かどうか。`Bool` を返す。 |

```moonbit
#derive(ToJson, FromJson, Debug, Eq)
pub(all) struct Package {
  name : String
  version : Int
}

test "roundtrip" {
  let p = Package::{ name: "cheats.mbt", version: 1 }
  let j = @json.to_json(p)
  inspect(j.stringify(), content="{\"name\":\"cheats.mbt\",\"version\":1}")
  let back : Package = @json.from_json(j)
  inspect(back == p, content="true")
}
```

## 動的な JSON ツリー {#json-tree}

| 構築 | 説明 |
|---|---|
| `@json.Json::object(map)` | オブジェクト。引数は `Map[String, Json]`。 |
| `@json.Json::array(arr)` | 配列。引数は `Array[Json]`。 |
| `@json.Json::string("x")` | 文字列値。 |
| `@json.Json::number(1.0)` | 数値（内部は `Double`）。 |
| `@json.Json::boolean(true)` | 真偽値。 |
| `@json.Json::null()` | null 値。`Json::Null` は読み取り専用のコンストラクタで、直接は作成できない。 |

| 読み取り | 説明 |
|---|---|
| `j.value("key")` | オブジェクトのフィールド。`Json?` を返す。 |
| `j.item(0)` | 配列の要素。`Json?` を返す。 |
| `j.as_string()` | 文字列を取り出す。型が合わなければ `None`。 |
| `j.as_number()` | 数値を取り出す（`Double?`）。 |
| `j.as_bool()` / `j.as_null()` | 真偽値 / null を取り出す。 |
| `j.as_array()` | 配列を取り出す。`Array[Json]?` を返す。 |
| `j.as_object()` | オブジェクトを取り出す。`Map[String, Json]?` を返す。 |
| `match j { Json::Object(m) => ...; _ => ... }` | 7 種のコンストラクタを直接パターンマッチ。 |

```moonbit
test "json tree" {
  let obj = @json.Json::object({
    "name": @json.Json::string("moon"),
    "stars": @json.Json::number(42.0),
  })
  inspect(obj.stringify(), content="{\"name\":\"moon\",\"stars\":42}")
  inspect(obj.value("name").is_empty(), content="false")
  inspect(obj.as_object().is_empty(), content="false")
}
```

## enum のシリアライズ形式 {#enum-style}

| 派生の書き方 | 効果 |
|---|---|
| `#derive(ToJson(style="legacy"))` | `{"$tag":"A","x":1}`。タグフィールドを保持。 |
| `#derive(ToJson(style="flat"))` | `["A", 1]`。よりコンパクト。 |
| `#derive(FromJson(style="legacy"))` | 対応するスタイルと組で使う。 |
| `#derive(ToJson(fields(x(rename="X"))))` | フィールド名の変更（粗い粒度の制御）。 |

> **注意** — 派生パラメータは粗い粒度の調整にのみ適します。フィールド配置を正確に制御したいときは `impl ToJson for T with to_json(self) { ... }` を手書きしてください。

> **注意** {{bad}} — `Json` の `Number` は `Double` で保存されるため、2^53 を超える整数は精度を失います。大きな整数を正確に保つ必要があるときは `preserve_number_repr=true` でパースするか、大きな整数を文字列としてエンコードしてください。
