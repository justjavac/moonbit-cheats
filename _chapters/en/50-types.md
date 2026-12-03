# Generics and traits {#generics}

MoonBit has only two abstraction mechanisms: **generics** (compile-time monomorphization) and **traits** (behavioral constraints). There is no inheritance and no vtable syntax.

## Generics {#generic}

| Example | Description |
|---|---|
| `fn[T] id(x : T) -> T { x }` | Type parameters go after `fn`. |
| `fn[A, B] pair(a : A, b : B) -> (A, B) { (a, b) }` | Multiple type parameters. |
| `fn[T : Show] f(x : T) -> String { x.to_string() }` | Constrain a type parameter with a trait; `+` joins multiple bounds. |
| `struct Box[T] { value : T }` | Generic struct. |
| `enum Tree[T] { Leaf(T); Node(Tree[T], Tree[T]) }` | Generic recursive enum. |
| `pub impl[T] Size for Box[T] with size(self) { ... }` | Generic trait implementation; the `[T]` after `impl` declares the type parameter. |
| `#derive(Debug)` | The derived implementation automatically adds the same bounds to the fields. |

## Defining traits {#traits}

| Example | Description |
|---|---|
| `trait T { method(Self) -> Int }` | Define a trait; method signatures **omit `fn`**, and `Self` refers to the implementing type. |
| `pub trait T { ... }` | Export a trait; by default it can only be implemented in the current package. |
| `pub(open) trait T { ... }` | Allow types **outside the package** to implement the trait. |
| `trait T { f(Self) -> Int; g(Self) -> String }` | A trait can declare multiple methods. |
| `impl T for S with f(self) { ... }` | Implement **one** method; multiple methods need multiple `impl` blocks. |
| `pub impl T for S with f(self) { ... }` | Export the implementation so generic code outside the package can use it. |
| `pub extend S with T::{f}` | Promote a trait method to `s.f()` method-call syntax. |
| `T::f(value)` | Explicit qualified call, common in generic contexts. |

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

## Operator overloading {#operators}

| Syntax | trait and method | Example |
|---|---|---|
| `a + b` | `Add::add` | `Vec(1, 2) + Vec(3, 4)` |
| `a - b` | `Sub::sub` | `a - b` |
| `a * b` | `Mul::mul` | `a * 2` |
| `a / b` | `Div::div` | `a / 2` |
| `a % b` | `Mod::mod` | `a % 2` |
| `-a` | `Neg::neg` | `-a` |
| `a == b` / `a != b` | `Eq::equal` / `not_equal` | `p == q` |
| `a < b` etc. | `Compare::compare` | `p < q` |
| `a & b` / `a \| b` / `a ^ b` | `BitAnd::land` / `BitOr::lor` / `BitXOr::lxor` | Bitwise operations |
| `a << n` / `a >> n` | `Shl::shl` / `Shr::shr` | Shift |
| `a[i]` | `at` | Index read |
| `a[i] = v` | `set` | Index write |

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

## Deriving {#derive}

| Derive | Generated |
|---|---|
| `#derive(Debug)` | Structured debug output, paired with `@debug.to_string` and `debug_inspect`. |
| `#derive(Eq)` | `==` / `!=`, comparing field by field. |
| `#derive(Compare)` | `<`, `<=`, `>`, `>=`; enums compare by declaration order. |
| `#derive(Hash)` | Usable as a `Map` / `Set` key. |
| `#derive(Default)` | `Default::default()`; an enum must have exactly one no-argument constructor. |
| `#derive(ToJson)` | Serialize to JSON, paired with `@json.to_json`. |
| `#derive(FromJson)` | Deserialize from JSON, paired with `@json.from_json`. |
| `#derive(Arbitrary)` | Generate random values, used for property testing. |

```moonbit
#derive(Debug, Eq, Compare, Hash, Default)
pub(all) struct Config {
  host : String
  port : Int
}

/// Deriving only generates the implementation; to make the method usable, promote it explicitly.
pub extend Config with Debug::{to_repr}

test "derive" {
  let c : Config = Default::default()
  inspect(c.port, content="0")
  inspect(@debug.to_string(c), content="{ host: \"\", port: 0 }")
}
```

> **Note** {{bad}} — The old syntax that writes `derive(...)` after the type is deprecated {{dep}}; put `#derive(...)` **before** the declaration. `#derive(Show)` is likewise deprecated; use `Debug` for debugging.

> **Note** {{bad}} — Derived trait methods do **not automatically** appear in method calls; you need `pub extend Type with Trait::{method}` to use `value.method()` outside the package.
