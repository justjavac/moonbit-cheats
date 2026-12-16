# Functions and behavior {#functions}

Functions are the basic unit of organization in MoonBit: top-level functions, methods, and closures all share the same `fn` syntax.

## Defining functions {#fn-defs}

| Example | Description |
|---|---|
| `fn f(x : Int) -> Int { x + 1 }` | Plain function; the last expression is the return value. |
| `fn f() -> Unit { }` | No return value; `-> Unit` can be omitted. |
| `fn main { }` | Program entry point; no parameters, no return value. |
| `pub fn f() -> Int { 1 }` | Exported outside the package; defaults to `priv`. |
| `fn[T] id(x : T) -> T { x }` | **Generic parameters go after `fn`**, not after the function name. |
| `fn[A, B] pair(a : A, b : B) -> (A, B) { (a, b) }` | Multiple type parameters. |
| `fn[T : Show + Eq] f(x : T) -> Unit { }` | Generics with trait bounds. |
| `fn f(x~ : Int) -> Int { x }` | **Required labeled argument**; callers must write `x=`. |
| `fn f(x? : Int = 0) -> Int { x }` | **Optional labeled argument** with a default value. |
| `fn f(x : Int, y? : Int = 1) -> Int { x + y }` | Positional and labeled arguments can be mixed; labeled arguments come last. |
| `fn f() -> Int raise MyError { ... }` | Declares that `MyError` may be thrown; errors propagate upward automatically. |
| `fn f() -> Int raise { ... }` | When the exact error type doesn't matter, write just `raise`. |
| `async fn f() -> Int { ... }` | Async function; no `await` at the call site, you get the result directly. |
| `extern "C" fn f(x : Int) -> Int = "sym"` | External function declaration; see [FFI](#ffi). |
| `fn f() -> Int { return 1 }` | `return` is for early returns; the final expression need not use `return`. |

```moonbit
/// Compute factorial; `///` comments go into the docs and are exercised by tests.
pub fn factorial(n : Int) -> Int {
  if n <= 1 {
    1
  } else {
    n * factorial(n - 1)
  }
}
```

> Top-level functions are **mutually recursive by default** and need no forward declarations; local `fn`s can also recurse.

## Calls and labeled arguments {#calls}

| Example | Description |
|---|---|
| `f(1, 2)` | Positional call. |
| `f(x=1, y=2)` | Labeled arguments may be given in any order. |
| `f(x~, y~)` | Shorthand: `x=x, y=y`, passing variables of the same name directly. |
| `f(1)` | Omits optional arguments that have defaults. |
| `p.area()` | Method-call syntax; equivalent to `Shape::area(p)`. |
| `Shape::area(p)` | Explicit qualified call, avoiding ambiguity with same-named methods. |
| `xs.map(fn(x) { x * 2 })` | Pass a closure as a value. |
| `xs.map(double)` | Named functions are first-class values too. |
| `expr \|> f` | Pipe: passes the left result as the first argument of the right function. |
| `expr \|> x => { x + 1 }` | Pipe with an anonymous function; `x => expr` is closure shorthand. |

## Methods and trait implementations {#methods}

| Example | Description |
|---|---|
| `fn Type::method(self : Type) -> Int { ... }` | Adds an **inherent method** to a type, callable as `value.method()`. |
| `fn Type::new(x : Int) -> Type { ... }` | Associated function (no `self`), called as `Type::new(1)`. |
| `impl Trait for Type with method(self) { ... }` | Implements **one** trait method; multiple methods need multiple `impl` blocks. |
| `pub impl Trait for Type with method(self) { ... }` | Exports the trait implementation so generic code outside the package can use it. |
| `pub extend Type with Trait::{method}` | **Promotes** a trait method to method-call syntax (`value.method()`). |
| `impl Add for Vec with add(self, other) { ... }` | Operator overloading; see [Generics and traits](#generics). |

```moonbit
pub(all) struct Rect {
  width : Double
  height : Double
}

/// Inherent method: the first parameter is self.
pub fn Rect::area(self : Rect) -> Double {
  self.width * self.height
}

/// Associated function: no self.
pub fn Rect::square(side : Double) -> Rect {
  { width: side, height: side }
}

test "methods" {
  let r = Rect::square(2.0)
  inspect(r.area(), content="4")
}
```

## Closures {#closures}

| Example | Description |
|---|---|
| `fn(x) { x * 2 }` | Anonymous function; parameter types can be inferred. |
| `fn(x : Int) -> Int { x * 2 }` | Fully annotated anonymous function. |
| `x => x * 2` | Single-expression shorthand, common with `\|>` and higher-order functions. |
| `let f = fn(x) { x + 1 }` | Closures are values: bind them, pass them, return them. |
| `fn() { counter.val = counter.val + 1 }` | Closures capture outer variables; use `Ref` for captured mutable state. |

```moonbit
test "closures" {
  let double = fn(x : Int) -> Int { x * 2 }
  debug_inspect([1, 2, 3].map(double), content="[2, 4, 6]")
  debug_inspect([1, 2, 3].map(x => x + 1), content="[2, 3, 4]")
}
```

## Special functions {#special-fns}

| Example | Description |
|---|---|
| `test "name" { ... }` | Test block; `moon test` collects and runs it. |
| `test { ... }` | Anonymous test block; the name is generated automatically. |
| `async test "name" { ... }` | Async test. |
| `fn main { ... }` | Executable package entry point, paired with `pkgtype(kind: "executable")`. |
| `test "bench ..." (b : @bench.T) { b.bench(...) }` | Benchmark: import `moonbitlang/core/bench` and run with `moon bench` (`moon test` skips it). |
| `extern "js" fn f() -> Int = "() => 1"` | JS-backend FFI; the body is JavaScript source. |
| `extern "C" fn f(x : Int) -> Int = "c_symbol"` | Native-backend FFI. |

> **Pitfall** {{bad}} — Top-level functions are mutually recursive by default, and a local `fn` can recurse into itself, but **local functions cannot call each other mutually**. If you hit an "unbound identifier" error, move one of them to top level.
