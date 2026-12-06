# JSON {#json}

JSON 支援分兩層：`#derive(ToJson, FromJson)` 做型別級序列化，`@json.Json` 提供動態樹操作。

## 型別級序列化 {#derive-json}

| 範例 | 說明 |
|---|---|
| `#derive(ToJson)` | 為結構體 / 列舉產生序列化實作。 |
| `#derive(FromJson)` | 產生反序列化實作。 |
| `#derive(ToJson, FromJson, Eq)` | 一起衍生，方便往返測試。 |
| `@json.to_json(value)` | 任意 `ToJson` 值 → `Json`。 |
| `json.stringify()` | `Json` → 精簡字串。 |
| `json.stringify(indent=2)` | 帶縮排的格式化輸出。 |
| `@json.parse(text)` | 字串 → `Json`，失敗時 `raise ParseError`。 |
| `@json.from_json(json)` | `Json` → 具體型別，失敗時 `raise JsonDecodeError`。 |
| `@json.valid(text)` | 是否為合法 JSON，回傳 `Bool`。 |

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

## 動態 JSON 樹 {#json-tree}

| 建構 | 說明 |
|---|---|
| `@json.Json::object(map)` | 物件，參數是 `Map[String, Json]`。 |
| `@json.Json::array(arr)` | 陣列，參數是 `Array[Json]`。 |
| `@json.Json::string("x")` | 字串值。 |
| `@json.Json::number(1.0)` | 數字值（內部是 `Double`）。 |
| `@json.Json::boolean(true)` | 布林值。 |
| `@json.Json::null()` | null 值；`Json::Null` 是唯讀建構子，不能直接建立。 |

| 讀取 | 說明 |
|---|---|
| `if j is Json::Object(m) { m.get("key") }` | 取物件欄位（`Json?`）；`Json::value` 已棄用。 |
| `if j is Json::Array(a) { a.get(0) } else { None }` | 取陣列元素（`Json?`）。 |
| `if j is Json::String(s) { Some(s) } else { None }` | 取字串，型別不符回傳 `None`。 |
| `if j is Json::Number(n, ..) { Some(n) } else { None }` | 取數字（`Double?`）。 |
| `if j is Json::True { Some(true) } else if j is Json::False { Some(false) } else { None }` | 取布林值。 |
| `if j is Json::Null { Some(()) } else { None }` | 判斷 null。 |
| `if j is Json::Array(a) { Some(a) } else { None }` | 取陣列（`ArrayView[Json]?`）。 |
| `j.item(0)` / `j.as_string()` / `j.as_number()` / `j.as_bool()` / `j.as_null()` / `j.as_array()` {{dep}} | 舊訪問器，皆已棄用，請改用上述模式匹配。 |
| `match j { Json::Object(m) => ...; _ => ... }` | 直接模式匹配七種建構子。 |

```moonbit
test "json tree" {
  let obj = @json.Json::object({
    "name": @json.Json::string("moon"),
    "stars": @json.Json::number(42.0),
  })
  inspect(obj.stringify(), content="{\"name\":\"moon\",\"stars\":42}")
  let name = match obj {
    @json.Json::Object(m) => m.get("name")
    _ => None
  }
  inspect(name is Some(_), content="true")
}
```

## 列舉的序列化樣式 {#enum-style}

| 衍生寫法 | 效果 |
|---|---|
| `#derive(ToJson(style="legacy"))` | `{"$tag":"A","x":1}`，保留標籤欄位。 |
| `#derive(ToJson(style="flat"))` | `["A",{"x":1}]`，更精簡；帶標籤參數仍是物件。 |
| `#derive(FromJson(style="legacy"))` | 與對應樣式配對使用。 |
| `#derive(ToJson(fields(x(rename="X"))))` | 欄位重新命名（僅結構體，粗粒度控制）。 |

> **注意** —— 這些衍生參數的行為仍可能變動，只適合粗粒度調整；需要精確控制欄位佈局時，手寫 `impl ToJson for T with to_json(self) { ... }`。

> **注意** {{bad}} —— `Json` 的 `Number` 用 `Double` 儲存，超過 2^53 的整數會遺失精度；需要精確保留大整數時，用 `preserve_number_repr=true` 解析，或把大整數編碼成字串。
