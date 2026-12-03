// 速查表「数据结构 / 函数 / 控制流 / 模式匹配」章节的可运行示例。
// 这些片段与 content/*.md 中的代码块保持同步，由 moon check / moon test 验证。

///|
#derive(Debug, Eq, Compare)
pub(all) struct Point {
  x : Int
  mut y : Int
}

///|
#derive(Debug)
pub(all) enum Shape {
  Circle(radius~ : Double)
  Rect(width~ : Double, height~ : Double)
  Empty
}

///|
pub fn Shape::area(self : Shape) -> Double {
  match self {
    Circle(radius~) => 3.14159 * radius * radius
    Rect(width~, height~) => width * height
    Empty => 0.0
  }
}

///|
pub fn[T] identity(x : T) -> T {
  x
}

///|
pub fn greet(name~ : String, greeting? : String = "Hello") -> String {
  "\{greeting}, \{name}!"
}

///|
test "data structures" {
  let p = Point::{ x: 1, y: 2 }
  let q : Point = { x: 3, y: 4 }
  p.y = 9
  inspect(p.y, content="9")
  inspect(identity(q.x), content="3")
  let updated = Point::{ ..p, y: 1 }
  inspect(updated.y, content="1")
  inspect(Shape::Circle(radius=1.0).area() > 3.0, content="true")
}

///|
test "functions and labels" {
  let name = "Moon"
  inspect(greet(name~), content="Hello, Moon!")
  inspect(greet(name="Moon", greeting="Hi"), content="Hi, Moon!")
  let double = fn(x : Int) -> Int { x * 2 }
  debug_inspect([1, 2, 3].map(double), content="[2, 4, 6]")
  debug_inspect([1, 2, 3].map(x => x + 1), content="[2, 3, 4]")
  inspect([1, 2, 3] |> xs => { xs.length() }, content="3")
}

///|
fn sign(x : Int) -> String {
  if x > 0 {
    "positive"
  } else if x < 0 {
    "negative"
  } else {
    "zero"
  }
}

///|
test "control flow" {
  inspect(sign(1), content="positive")
  let mut sum = 0
  for i in 0..<10 {
    sum = sum + i
  }
  inspect(sum, content="45")
  let total = for i = 0, acc = 0 {
    if i < 5 {
      continue i + 1, acc + i
    } else {
      break acc
    }
  }
  inspect(total, content="10")
  let found : Int? = while sum < 100 {
    sum = sum + 20
    if sum > 50 {
      break Some(sum)
    }
  } nobreak {
    None
  }
  debug_inspect(found, content="Some(65)")
}

///|
fn classify(x : Int) -> String {
  guard x >= 0 else { return "negative" }
  match x {
    0 => "zero"
    1..=9 => "digit"
    _ => "large"
  }
}

///|
fn first_or_zero(xs : Array[Int]) -> Int {
  guard xs is [first, .. _] else { return 0 }
  first
}

///|
test "patterns" {
  inspect(classify(-1), content="negative")
  inspect(classify(0), content="zero")
  inspect(classify(5), content="digit")
  inspect(first_or_zero([7, 8]), content="7")
  let opt : Int? = Some(3)
  if opt is Some(v) {
    inspect(v, content="3")
  }
  let c = 'x'
  let letter = match c {
    'a'..='z' => "lower"
    _ => "other"
  }
  inspect(letter, content="lower")
}
