# Control flow {#control}

`if`, `match`, and loops are all **expressions**; they can appear on the right side of an assignment or as a function return value.

## Conditionals {#if}

| Example | Description |
|---|---|
| `if x > 0 { "正" } else { "非正" }` | The `if` expression returns the common type of both branches. |
| `if a { 1 } else if b { 2 } else { 3 }` | `else if` chain. |
| `if cond { do_something() }` | Without `else` it returns `Unit` and can only be used as a statement. |
| `let x = if cond { 1 } else { 2 }` | Assign a conditional expression to a variable. |
| `guard x > 0 else { return }` | **Guard**: runs the `else` block when the condition fails; it can yield a fallback value or diverge with `return`/`raise`. |
| `guard opt is Some(v) else { fail("空值") }` | Guard plus pattern matching; binds `v` in place on success. |

```moonbit
fn sign(x : Int) -> String {
  if x > 0 {
    "positive"
  } else if x < 0 {
    "negative"
  } else {
    "zero"
  }
}
```

## Pattern matching {#match}

| Example | Description |
|---|---|
| `match x { 0 => "零"; _ => "非零" }` | Basic match; branches are separated by newlines or `;`. |
| `match opt { Some(v) => v; None => 0 }` | Destructure `Option`. |
| `match e { Circle(r) => ...; Rect(w, h) => ... }` | Destructure enum constructors. |
| `match p { { x, y } => x + y }` | Destructure struct fields. |
| `match xs { [] => 0; [x, .. rest] => x }` | Array pattern; `.. rest` binds the remainder. |
| `match c { 'a'..='z' => 1; _ => 0 }` | Range pattern. |
| `match x { A \| B => 1; _ => 0 }` | Or pattern; several patterns share a branch. |
| `Some(x) if x > 0 => x` | Branch guard, written before `=>`. |
| `match t { (a, b) => a + b }` | Tuple destructuring. |
| `match s { "yes" => true; _ => false }` | String literal pattern. |

```moonbit
pub(all) enum Shape {
  Circle(radius~ : Double)
  Rect(width~ : Double, height~ : Double)
  Empty
}

fn area(s : Shape) -> Double {
  match s {
    Circle(radius~) => 3.14159 * radius * radius
    Rect(width~, height~) => width * height
    Empty => 0.0
  }
}
```

## Loops {#loops}

| Example | Description |
|---|---|
| `for x in xs { ... }` | Iterate over arrays, Maps, strings, and iterators. |
| `for i, x in xs { ... }` | Get the index and element together. |
| `for i in 0..<n { ... }` | Half-open range; usable in `for .. in` and list comprehensions. |
| `for i in 0..<=n { ... }` | Ascending inclusive range (the compiler also accepts `0..=n`). |
| `for i in n>..0 { ... }` | Descending: excludes the start, includes the end. |
| `for i in n>=..0 { ... }` | Descending: includes both start and end. |
| `[ for x in xs => x * x ]` | List comprehension; an `if` filter can precede `=>`. |
| `for k, v in map { ... }` | Iterate over Map key-value pairs; order is undefined. |
| `while cond { ... }` | Conditional loop. |
| `while cond { ... } nobreak { ... }` | The `nobreak` block runs when the loop **ends normally** (without hitting `break`). |
| `for i = 0 { ... continue i + 1 ... break i }` | Functional loop: state is carried explicitly, and `break` yields the result. |
| `for i = 0; i < n; i = i + 1 { ... }` | C-style header; use `,` to carry multiple states. |
| `for i = 0, sum = 0; i <= n; i = i + 1, sum = sum + i { } nobreak { sum }` | Multiple states plus the value taken when the loop ends normally. |
| `break` / `continue` | Break out of / continue the current loop; `break value` makes the loop expression return `value`. |
| `outer~: for x in xs { ... break outer~ v } nobreak { default }` | Labeled loop; a valued `break` needs `nobreak` to supply the no-break result. |

```moonbit
test "loops" {
  // Range loop
  let mut sum = 0
  for i in 0..<10 {
    sum = sum + i
  }
  inspect(sum, content="45")

  // Iterate with indices
  let names = ["a", "b"]
  let mut out = ""
  for i, name in names {
    out = out + "\{i}:\{name};"
  }
  inspect(out, content="0:a;1:b;")

  // Functional loop: put state in the loop header
  let total = for i = 0, acc = 0 {
    if i < 5 {
      continue i + 1, acc + i
    } else {
      break acc
    }
  }
  inspect(total, content="10")
}
```

> **Note** — The stateless functional loop `loop { ... }` is deprecated {{dep}}; for an infinite loop write `while true { ... }`, and when you need state write `for state = init { ... }`.

## Early return and divergence {#divergence}

| Example | Description |
|---|---|
| `return` | Return `Unit` from the function. |
| `return value` | Return a value early. |
| `raise MyError::Bad` | Raise an error; type-wise it is equivalent to diverging. |
| `fail("message")` | Raise a generic `Failure`, often used in tests and prototypes. |
| `abort("message")` | Terminate the program immediately; returns any type (`Never`). |
| `panic()` | Trigger a panic, no arguments; naming a test `test "panic ..."` marks it as an expected crash. |
| `defer cleanup()` | Runs when leaving scope, including on error, `return`, `break`, and `continue`; multiple `defer`s run in reverse order. |
| `errdefer cleanup()` | Runs only when the scope raises an error or an async task is cancelled. |

> **Idiom** {{hot}} — Prefer expressions over `return`: use the result of `if`/`match`/loops directly as the return value. The code is shorter and less likely to miss a branch.
