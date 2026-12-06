# JSON {#json}

JSON support comes in two layers: `#derive(ToJson, FromJson)` for type-level serialization, and `@json.Json` for dynamic tree operations.

## Type-level serialization {#derive-json}

| Example | Description |
|---|---|
| `#derive(ToJson)` | Generate a serialization implementation for structs / enums. |
| `#derive(FromJson)` | Generate a deserialization implementation. |
| `#derive(ToJson, FromJson, Eq)` | Derive together for convenient round-trip tests. |
| `@json.to_json(value)` | Any `ToJson` value → `Json`. |
| `json.stringify()` | `Json` → compact string. |
| `json.stringify(indent=2)` | Indented, pretty-printed output. |
| `@json.parse(text)` | String → `Json`; raises `ParseError` on failure. |
| `@json.from_json(json)` | `Json` → concrete type; raises `JsonDecodeError` on failure. |
| `@json.valid(text)` | Whether it is valid JSON; returns `Bool`. |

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

## Dynamic JSON tree {#json-tree}

| Constructor | Description |
|---|---|
| `@json.Json::object(map)` | Object; the argument is `Map[String, Json]`. |
| `@json.Json::array(arr)` | Array; the argument is `Array[Json]`. |
| `@json.Json::string("x")` | String value. |
| `@json.Json::number(1.0)` | Number value (internally a `Double`). |
| `@json.Json::boolean(true)` | Boolean value. |
| `@json.Json::null()` | Null value; `Json::Null` is a read-only constructor and cannot be created directly. |

| Accessor | Description |
|---|---|
| `if j is Json::Object(m) { m.get("key") }` | Object field (`Json?`); `Json::value` is deprecated. |
| `if j is Json::Array(a) { a.get(0) } else { None }` | Array element (`Json?`). |
| `if j is Json::String(s) { Some(s) } else { None }` | Get the string; returns `None` on type mismatch. |
| `if j is Json::Number(n, ..) { Some(n) } else { None }` | Get the number (`Double?`). |
| `if j is Json::True { Some(true) } else if j is Json::False { Some(false) } else { None }` | Get the boolean. |
| `if j is Json::Null { Some(()) } else { None }` | Test for null. |
| `if j is Json::Array(a) { Some(a) } else { None }` | Get the array (`ArrayView[Json]?`). |
| `j.item(0)` / `j.as_string()` / `j.as_number()` / `j.as_bool()` / `j.as_null()` / `j.as_array()` {{dep}} | Legacy accessors, all deprecated; use the pattern matches above. |
| `match j { Json::Object(m) => ...; _ => ... }` | Pattern-match the seven constructors directly — the general form. |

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

## Enum serialization styles {#enum-style}

| Derive form | Effect |
|---|---|
| `#derive(ToJson(style="legacy"))` | `{"$tag":"A","x":1}`, keeps the tag field. |
| `#derive(ToJson(style="flat"))` | `["A",{"x":1}]`, more compact; labeled payloads remain objects. |
| `#derive(FromJson(style="legacy"))` | Used paired with the matching style. |
| `#derive(ToJson(fields(x(rename="X"))))` | Field renaming (structs only, coarse-grained control). |

> **Note** — The behavior of these derive parameters may still change. They are only good for coarse adjustments; when you need precise control over field layout, write `impl ToJson for T with to_json(self) { ... }` by hand.

> **Note** {{bad}} — `Json`'s `Number` is stored as a `Double`, so integers beyond 2^53 lose precision; to preserve large integers exactly, parse with `preserve_number_repr=true` or encode them as strings.
