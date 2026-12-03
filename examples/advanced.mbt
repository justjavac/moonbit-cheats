// 速查表「泛型与 trait / 错误处理 / 异步 / 幕后」章节的可运行示例。

///|
pub trait Shape2 {
  area(Self) -> Double
  name(Self) -> String
}

///|
pub(all) struct Circle2 {
  r : Double
}

///|
pub impl Shape2 for Circle2 with area(self) {
  3.14159 * self.r * self.r
}

///|
pub impl Shape2 for Circle2 with name(_self) {
  "circle"
}

///|
pub fn[T : Shape2] describe(s : T) -> String {
  "\{T::name(s)}: \{T::area(s)}"
}

///|
pub(all) struct Vec2(Int, Int)

///|
pub impl Add for Vec2 with add(self, other) {
  Vec2(self.0 + other.0, self.1 + other.1)
}

///|
#derive(Debug, Eq, Compare, Hash, Default)
pub(all) struct Config2 {
  host : String
  port : Int
}

///|
pub extend Config2 with Debug::{to_repr}

///|
pub trait Size {
  size(Self) -> Int
}

///|
#derive(Debug)
pub(all) struct Box2[T] {
  value : T
}

///|
pub impl[T] Size for Box2[T] with size(_self) {
  1
}

///|
test "traits and generics" {
  inspect(describe(Circle2::{ r: 1.0 }).has_prefix("circle"), content="true")
  let v = Vec2(1, 2) + Vec2(3, 4)
  inspect(v.0, content="4")
  let c : Config2 = Default::default()
  inspect(c.port, content="0")
  inspect(@debug.to_string(c), content="{ host: \"\", port: 0 }")
  inspect(Size::size(Box2::{ value: 1 }), content="1")
}

///|
pub suberror ParseError {
  Empty
  BadChar(Char)
}

///|
fn parse_digit(c : Char) -> Int raise ParseError {
  if c >= '0' && c <= '9' {
    c.to_int() - '0'.to_int()
  } else {
    raise ParseError::BadChar(c)
  }
}

///|
fn first_digit(cs : Array[Char]) -> Int raise ParseError {
  guard cs.length() > 0 else { raise ParseError::Empty }
  parse_digit(cs[0])
}

///|
fn parse_two(a : Char, b : Char) -> Int raise ParseError {
  parse_digit(a) * 10 + parse_digit(b)
}

///|
test "checked errors" {
  inspect(parse_digit('7') catch { _ => -1 }, content="7")
  inspect(parse_two('1', '2') catch { _ => -1 }, content="12")
  let empty = first_digit([]) catch {
    ParseError::Empty => -2
    _ => -1
  }
  inspect(empty, content="-2")
  let r : Result[Int, ParseError] = try Ok(parse_digit('x')) catch { e => Err(e) }
  inspect(r is Err(_), content="true")
  let msg = match r {
    Ok(v) => v.to_string()
    Err(ParseError::BadChar(c)) => "bad: \{c}"
    Err(_) => "other"
  }
  inspect(msg, content="bad: x")
  let doubled = parse_digit('4') catch { _ => 0 } noraise { v => v * 2 }
  inspect(doubled, content="8")
}

///|
async fn fetch(n : Int) -> Int {
  @async.pause()
  n * 2
}

///|
async test "async basics" {
  inspect(fetch(3), content="6")
  let xs = @async.all([() => fetch(1), () => fetch(2)])
  debug_inspect(xs, content="[2, 4]")
}

///|
priv struct Counter {
  mut value : Int
}

///|
fn bump(c : Counter) -> Unit {
  c.value = c.value + 1
}

///|
test "reference semantics" {
  let c = Counter::{ value: 0 }
  bump(c)
  inspect(c.value, content="1")
  let r = Ref(1)
  r.val = r.val + 1
  inspect(r.val, content="2")
}
