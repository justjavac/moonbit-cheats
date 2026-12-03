// 速查表「字符串 / 集合 / 数字 / JSON」章节的可运行示例。

///|
test "string operations" {
  let s = "  Hello, MoonBit  "
  let t = s.trim()
  inspect(t, content="Hello, MoonBit")
  inspect(t.to_upper(), content="HELLO, MOONBIT")
  inspect(t.replace(old="MoonBit", new="World"), content="Hello, World")
  inspect(t.has_prefix("Hello"), content="true")
  inspect(t[7:11], content="Moon")
  inspect(t.split(", ").collect().length(), content="2")
  inspect(String::from_array(['a', 'b']), content="ab")
  inspect(@string.parse_int("42") catch { _ => 0 }, content="42")
  inspect(@string.parse_int("ff", radix=16) catch { _ => 0 }, content="255")
  let name = "MoonBit"
  inspect("Hello, \{name}!", content="Hello, MoonBit!")
  inspect("ab".char_length(), content="2")
  let sb = StringBuilder()
  sb.write_string("count = ")
  sb.write_object(3)
  inspect(sb.to_string(), content="count = 3")
}

///|
test "array and fixed array" {
  let a = [3, 1, 2]
  a.push(4)
  a.sort()
  debug_inspect(a, content="[1, 2, 3, 4]")
  debug_inspect(a.map(x => x * 2), content="[2, 4, 6, 8]")
  debug_inspect(a.filter(x => x > 2), content="[3, 4]")
  inspect(a.fold(init=0, fn(acc, x) { acc + x }), content="10")
  debug_inspect(a[1:3].to_owned(), content="[2, 3]")
  let b = a.copy()
  b.push(5)
  inspect(a.length(), content="4")
  let f : FixedArray[Int] = FixedArray::make(3, 0)
  f[0] = 7
  debug_inspect(f[:].to_owned(), content="[7, 0, 0]")
}

///|
test "map and set" {
  let m : Map[String, Int] = { "a": 1, "b": 2 }
  m["c"] = 3
  debug_inspect(m.get("a"), content="Some(1)")
  inspect(m.get_or_default("z", 0), content="0")
  inspect(m.length(), content="3")
  let mut total = 0
  for _k, v in m {
    total = total + v
  }
  inspect(total, content="6")
  debug_inspect(m.map(fn(_k, v) { v + 1 }).get("a"), content="Some(2)")
  let s = @hashset.HashSet::from_iter([1, 2].iter())
  s.insert(1)
  inspect(s.length(), content="2")
  inspect(s.contains(1), content="true")
}

///|
test "iterators are one-shot" {
  let it = [1, 2, 3, 4].iter()
  debug_inspect(it.take(2).collect(), content="[1, 2]")
  debug_inspect(it.drop(2).collect(), content="[]")
  inspect([1, 2, 3].iter().fold(init=0, fn(a, b) { a + b }), content="6")
}

///|
test "numbers" {
  inspect(1_000_000, content="1000000")
  inspect(0xFF, content="255")
  inspect(0b1010, content="10")
  inspect((42).to_string(radix=16), content="2a")
  inspect((-7) / 2, content="-3")
  inspect('A'.to_int(), content="65")
  debug_inspect((66).to_char(), content="Some('B')")
  inspect(Int::abs(-3), content="3")
  inspect(9.0.sqrt(), content="3")
  inspect(@math.pow(2.0, 10.0), content="1024")
  inspect(3.7.floor(), content="3")
}

///|
#derive(ToJson, FromJson, Debug, Eq)
pub(all) struct Package {
  name : String
  version : Int
}

///|
test "json roundtrip" {
  let p = Package::{ name: "cheats.mbt", version: 1 }
  let j = @json.to_json(p)
  inspect(j.stringify(), content="{\"name\":\"cheats.mbt\",\"version\":1}")
  let back : Package = @json.from_json(j)
  inspect(back == p, content="true")
  let v : @json.Json = @json.parse("{\"a\":1}") catch { _ => @json.Json::null() }
  inspect(v is @json.Json::Object(_), content="true")
  let a = match v {
    @json.Json::Object(o) => o.get("a")
    _ => None
  }
  inspect(a is Some(_), content="true")
}
