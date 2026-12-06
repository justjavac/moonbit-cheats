# JSON {#json}

JSON 支持分两层：`#derive(ToJson, FromJson)` 做类型级序列化，`@json.Json` 提供动态树操作。

## 类型级序列化 {#derive-json}

| 示例 | 说明 |
|---|---|
| `#derive(ToJson)` | 为结构体 / 枚举生成序列化实现。 |
| `#derive(FromJson)` | 生成反序列化实现。 |
| `#derive(ToJson, FromJson, Eq)` | 一起派生，方便往返测试。 |
| `@json.to_json(value)` | 任意 `ToJson` 值 → `Json`。 |
| `json.stringify()` | `Json` → 紧凑字符串。 |
| `json.stringify(indent=2)` | 带缩进的格式化输出。 |
| `@json.parse(text)` | 字符串 → `Json`，失败时 `raise ParseError`。 |
| `@json.from_json(json)` | `Json` → 具体类型，失败时 `raise JsonDecodeError`。 |
| `@json.valid(text)` | 是否是合法 JSON，返回 `Bool`。 |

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

## 动态 JSON 树 {#json-tree}

| 构造 | 说明 |
|---|---|
| `@json.Json::object(map)` | 对象，参数是 `Map[String, Json]`。 |
| `@json.Json::array(arr)` | 数组，参数是 `Array[Json]`。 |
| `@json.Json::string("x")` | 字符串值。 |
| `@json.Json::number(1.0)` | 数字值（内部是 `Double`）。 |
| `@json.Json::boolean(true)` | 布尔值。 |
| `@json.Json::null()` | null 值；`Json::Null` 是只读构造器，不能直接创建。 |

| 读取 | 说明 |
|---|---|
| `if j is Json::Object(m) { m.get("key") }` | 取对象字段（`Json?`）；`Json::value` 已弃用。 |
| `if j is Json::Array(a) { a.get(0) } else { None }` | 取数组元素（`Json?`）。 |
| `if j is Json::String(s) { Some(s) } else { None }` | 取字符串，类型不符返回 `None`。 |
| `if j is Json::Number(n, ..) { Some(n) } else { None }` | 取数字（`Double?`）。 |
| `if j is Json::True { Some(true) } else if j is Json::False { Some(false) } else { None }` | 取布尔值。 |
| `if j is Json::Null { Some(()) } else { None }` | 判断 null。 |
| `if j is Json::Array(a) { Some(a) } else { None }` | 取数组（`ArrayView[Json]?`）。 |
| `j.item(0)` / `j.as_string()` / `j.as_number()` / `j.as_bool()` / `j.as_null()` / `j.as_array()` {{dep}} | 旧访问器，均已被弃用，请改用上面的模式匹配。 |
| `match j { Json::Object(m) => ...; _ => ... }` | 直接模式匹配七种构造器，最通用。 |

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

## 枚举的序列化样式 {#enum-style}

| 派生写法 | 效果 |
|---|---|
| `#derive(ToJson(style="legacy"))` | `{"$tag":"A","x":1}`，保留标签字段。 |
| `#derive(ToJson(style="flat"))` | `["A",{"x":1}]`，更紧凑；带标签参数仍组成对象。 |
| `#derive(FromJson(style="legacy"))` | 与对应样式配对使用。 |
| `#derive(ToJson(fields(x(rename="X"))))` | 字段重命名（仅结构体，粗粒度控制）。 |

> **注意** — 这些派生参数的行为仍可能变化，只适合粗粒度调整；需要精确控制字段布局时，手写 `impl ToJson for T with to_json(self) { ... }`。

> **注意** {{bad}} — `Json` 的 `Number` 用 `Double` 存储，超过 2^53 的整数会丢精度；需要精确保留大整数时，用 `preserve_number_repr=true` 解析，或把大整数编码成字符串。
