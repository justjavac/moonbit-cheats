# 泛型与 trait {#generics}

MoonBit 的抽象机制只有两个：**泛型**（编译期单态化）与 **trait**（行为约束）。没有继承，也没有虚表语法。

## 泛型 {#generic}

| 示例 | 说明 |
|---|---|
| `fn[T] id(x : T) -> T { x }` | 类型参数写在 `fn` 之后。 |
| `fn[A, B] pair(a : A, b : B) -> (A, B) { (a, b) }` | 多个类型参数。 |
| `fn[T : Show] f(x : T) -> String { x.to_string() }` | 用 trait 约束类型参数，`+` 连接多个约束。 |
| `struct Box[T] { value : T }` | 泛型结构体。 |
| `enum Tree[T] { Leaf(T); Node(Tree[T], Tree[T]) }` | 泛型递归枚举。 |
| `pub impl[T] Size for Box[T] with size(self) { ... }` | 泛型 trait 实现；`impl` 后的 `[T]` 声明类型参数。 |
| `#derive(Debug)` | 派生实现会为字段自动加上同样的约束。 |

## 定义 trait {#traits}

| 示例 | 说明 |
|---|---|
| `trait T { method(Self) -> Int }` | 定义 trait；方法签名**不写 `fn`**，`Self` 指实现类型。 |
| `pub trait T { ... }` | 导出 trait；默认只能在当前包实现。 |
| `pub(open) trait T { ... }` | 允许**包外**类型实现该 trait。 |
| `trait T { f(Self) -> Int; g(Self) -> String }` | 一个 trait 可声明多个方法。 |
| `impl T for S with f(self) { ... }` | 实现**一个**方法；多个方法写多个 `impl` 块。 |
| `pub impl T for S with f(self) { ... }` | 导出实现，包外泛型代码才能使用。 |
| `pub extend S with T::{f}` | 把 trait 方法提升为 `s.f()` 方法调用语法。 |
| `T::f(value)` | 显式限定调用，泛型上下文中常用。 |

```moonbit
pub trait Shape {
  area(Self) -> Double
  name(Self) -> String
}

pub(all) struct Circle {
  r : Double
}

pub impl Shape for Circle with area(self) {
  3.14159 * self.r * self.r
}

pub impl Shape for Circle with name(self) {
  "circle"
}

pub fn[T : Shape] describe(s : T) -> String {
  "\{T::name(s)}: \{T::area(s)}"
}

test "trait" {
  inspect(describe(Circle::{ r: 1.0 }).has_prefix("circle"), content="true")
}
```

## 运算符重载 {#operators}

| 语法 | trait 与方法 | 示例 |
|---|---|---|
| `a + b` | `Add::add` | `Vec(1, 2) + Vec(3, 4)` |
| `a - b` | `Sub::sub` | `a - b` |
| `a * b` | `Mul::mul` | `a * 2` |
| `a / b` | `Div::div` | `a / 2` |
| `a % b` | `Mod::mod` | `a % 2` |
| `-a` | `Neg::neg` | `-a` |
| `a == b` / `a != b` | `Eq::equal` / `not_equal` | `p == q` |
| `a < b` 等 | `Compare::compare` | `p < q` |
| `a & b` / `a \| b` / `a ^ b` | `BitAnd::land` / `BitOr::lor` / `BitXOr::lxor` | 位运算 |
| `a << n` / `a >> n` | `Shl::shl` / `Shr::shr` | 移位 |
| `a[i]` | `at` | 索引读取 |
| `a[i] = v` | `set` | 索引写入 |

```moonbit
pub(all) struct Vec2(Int, Int)

pub impl Add for Vec2 with add(self, other) {
  Vec2(self.0 + other.0, self.1 + other.1)
}

test "operator" {
  let v = Vec2(1, 2) + Vec2(3, 4)
  inspect(v.0, content="4")
}
```

## 派生 {#derive}

| 派生 | 生成内容 |
|---|---|
| `#derive(Debug)` | 结构化调试输出，配合 `@debug.to_string` 与 `debug_inspect`。 |
| `#derive(Eq)` | `==` / `!=`，逐字段比较。 |
| `#derive(Compare)` | `<`、`<=`、`>`、`>=`；枚举按声明顺序比较。 |
| `#derive(Hash)` | 可用于 `Map` / `Set` 的键。 |
| `#derive(Default)` | `Default::default()`；枚举要求恰好一个无参构造器。 |
| `#derive(ToJson)` | 序列化为 JSON，配合 `@json.to_json`。 |
| `#derive(FromJson)` | 从 JSON 反序列化，配合 `@json.from_json`。 |
| `#derive(Arbitrary)` | 生成随机值，用于属性测试。 |

```moonbit
#derive(Debug, Eq, Compare, Hash, Default)
pub(all) struct Config {
  host : String
  port : Int
}

/// 派生只生成实现；要让方法可用，需显式提升。
pub extend Config with Debug::{to_repr}

test "derive" {
  let c : Config = Default::default()
  inspect(c.port, content="0")
  inspect(@debug.to_string(c), content="{ host: \"\", port: 0 }")
}
```

> **注意** {{bad}} — `derive(...)` 写在类型之后的旧语法已弃用 {{dep}}；请把 `#derive(...)` 放在声明**之前**。`#derive(Show)` 同样弃用，调试请用 `Debug`。

> **注意** {{bad}} — 派生的 trait 方法**不会自动**出现在方法调用里；需要 `pub extend Type with Trait::{method}` 才能在包外使用 `value.method()`。
