# Data structures {#data}

MoonBit defines all named types with three keywords: `struct`, `enum`, and `type`. There are no classes, inheritance, or null.

## Defining types {#type-defs}

| Example | Description |
|---|---|
| `struct S { x : Int; y : String }` | Defines a **struct**; fields are immutable by default. |
| `struct S { mut x : Int }` | `mut` fields can be modified in place; structs with `mut` fields are passed by reference. |
| `struct P(Int, String)` | **Tuple struct**, accessed via `.0`, `.1`; good for lightweight wrappers. |
| `struct H((Int) -> Unit)` | Single-field newtype, often used to give a function type a name. |
| `struct S {}` | Empty struct; construct with `S::{}` (`{}` is parsed as an empty Map). |
| `pub struct S { x : Int }` | **Readable and pattern-matchable** outside the package, but not constructible. |
| `pub(all) struct S { x : Int }` | **Readable and constructible** outside the package; use this when external code needs `S::{ x: 1 }`. |
| `enum E { A; B(Int); C(x~ : Int) }` | Defines an **enum** (algebraic data type): constructors with no arguments, positional arguments, or labeled arguments. |
| `enum E[T] { Leaf(T); Node(E[T], E[T]) }` | Generic recursive enum; constructors must start uppercase. |
| `#derive(Debug, Eq, Compare)` | Derives trait implementations **before** the type declaration. |
| `type UserId = Int` | Type alias with zero runtime cost; fully equivalent to `Int` and cannot be used as a distinct type. |
| `priv struct S` | Explicitly private (visible within the package); top-level declarations are private by default. |

```moonbit
#derive(Debug, Eq, Compare)
pub(all) struct Point {
  x : Int
  mut y : Int
}

pub(all) enum Shape {
  Circle(radius~ : Double)
  Rect(width~ : Double, height~ : Double)
  Empty
}
```

## Bindings and constants {#bindings}

| Example | Description |
|---|---|
| `let x = 1` | Immutable binding; the type is usually inferred. |
| `let mut y = 2`<br>`y = y + 1` | Mutable binding, **only for local variables**; globals and fields need an explicit `mut`. |
| `let x : Int64 = 1` | Explicit type annotation; integer literals are overloaded by target type. |
| `let (a, b) = (1, 2)` | Tuple destructuring binding. |
| `let Some(x) = opt` {{bad}} | A refutable pattern cannot be bound directly; use `match` or `guard`. |
| `const PI : Double = 3.14159` | Compile-time constant; the type must be annotated. |
| `let greeting : String = "hi"` | Top-level immutable global value; usually needs a type annotation. |
| `let mut counter : Int = 0` {{bad}} | A top-level `let` cannot be `mut`; for mutable state use `Ref` or a struct field. |

## Construction and access {#construct}

| Example | Description |
|---|---|
| `Point::{ x: 1, y: 2 }` | Construct a struct; the `Type::` prefix can be omitted when the type is known. |
| `{ x: 1, y: 2 }` | Shorthand when the target type is known (function arguments, return values, annotated `let`). |
| `Point::{ ..p, y: 3 }` | **Struct update**: copy the remaining fields of `p`, overriding `y`. |
| `p.x` | Named field access. |
| `p.0` | Positional field access on a tuple struct. |
| `p.y = 3` | Legal only when the field is declared `mut` and `p` is writable. |
| `Shape::Circle(radius=1.0)` | Enum constructor; labeled arguments use `name=` or `name~`. |
| `Shape::Empty` | A no-argument constructor is just a value. |
| `(1, "a")` | Tuple; element types may differ. |
| `()` | The unit value, which is also the unit type; functions without a return value return it. |
| `[1, 2, 3]` | Array literal, type `Array[Int]`. |
| `{ "a": 1, "b": 2 }` | Map literal, type `Map[String, Int]`. |
| `Ref(0)` | Mutable cell; read and write via `r.val`. |

## Built-in types {#builtin-types}

| Type | Description |
|---|---|
| `Int` | 32-bit signed integer (alias of `Int32`). |
| `Int64` / `UInt64` | 64-bit integer. |
| `UInt` | 32-bit unsigned integer (`UInt32`). |
| `Int16` / `UInt16` | 16-bit integer. |
| `Byte` | 8-bit unsigned byte. |
| `Double` / `Float` | 64-bit / 32-bit floating point. |
| `Bool` | `true` / `false`. |
| `Char` | Unicode scalar value; literals `'a'`, `'\n'`, `'中'`. |
| `String` | **Immutable UTF-16** string; `s[i]` returns a code unit (`UInt16`). |
| `StringView` | String slice view, obtained via `s[:]`, zero-copy. |
| `Bytes` / `BytesView` | Immutable byte sequence and view; literal `b"abc"`. |
| `Array[T]` | Growable array with reference semantics. |
| `FixedArray[T]` | Fixed-length array; the length does not change after creation. |
| `ArrayView[T]` | Array view, obtained via `a[:]` or `a[1:3]`. |
| `Map[K, V]` | Hash table; iteration order is undefined, so do not rely on insertion order. |
| `Set[T]` | Hash set from `moonbitlang/core/hashset`, written `@hashset.HashSet[T]`. |
| `Option[T]` / `T?` | `Some(v)` or `None`, replacing null. |
| `Result[T, E]` | `Ok(v)` or `Err(e)`, for explicit error values. |
| `Unit` | Unit type; the value is written `()`. |
| `Ref[T]` | Mutable reference cell, used to make primitive types modifiable by reference. |

> **Note** {{bad}} — `String` is UTF-16, so `s.length()` counts **code units**, not characters; emoji and other supplementary-plane characters take two code units. To count by character, use `s.char_length()`.
