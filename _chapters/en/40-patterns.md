# Pattern matching {#patterns}

Patterns appear in `match` branches, `guard`, `let` destructuring, and `is` expressions. The compiler checks **exhaustiveness**: a missing branch is a hard error.

## Pattern reference {#pattern-kinds}

| Pattern | Description |
|---|---|
| `_` | Wildcard; matches any value without binding. |
| `x` | Variable pattern; binds the whole value (starts lowercase). |
| `42` / `"ok"` / `'a'` / `true` | Literal pattern. |
| `Some(x)` / `None` | `Option` constructor pattern. |
| `Ok(v)` / `Err(e)` | `Result` constructor pattern. |
| `Circle(radius~)` | Enum constructor plus **labeled field** destructuring. |
| `Circle(radius=r)` | Same as above, writing the field name explicitly. |
| `Rect(w, h)` | Positional constructor destructuring. |
| `Empty` | No-argument constructor pattern. |
| `{ x, y }` | Struct field destructuring; the field name is the binding name. |
| `{ x, .. }` | Take only some fields, ignoring the rest. |
| `(a, b)` | Tuple destructuring. |
| `[]` / `[x]` / `[x, .. rest]` | Array pattern; `.. rest` binds the remaining slice (`ArrayView`). |
| `[first, .. _middle, last]` | Take the first and last elements, ignoring the middle. |
| `A \| B` | Or pattern; several patterns share one branch. |
| `'a'..='z'` | Range pattern (characters, integers). |
| `pat if cond` | Branch guard: match first, then test the condition. |
| `x is Some(_)` | `is` expression; returns `Bool` and can be used directly in `if`/`guard`. |

## Using patterns in match {#match-patterns}

```moonbit
fn describe(xs : Array[Int]) -> String {
  match xs {
    [] => "空"
    [x] => "一个元素：\{x}"
    [first, .. rest] if rest.length() > 2 => "长数组，首项 \{first}"
    [first, .. _] => "短数组，首项 \{first}"
  }
}
```

```moonbit
fn classify(c : Char) -> String {
  match c {
    '0'..='9' => "digit"
    'a'..='z' | 'A'..='Z' => "letter"
    ' ' | '\t' | '\n' => "space"
    _ => "other"
  }
}
```

## Destructuring and guards {#destructure}

| Form | Description |
|---|---|
| `let (a, b) = (1, 2)` | Tuple destructuring; must be exhaustive. |
| `guard p is { x, y } else { return }` | Struct destructuring plus guard; exits early on failure. |
| `guard xs is [first, .. rest] else { ... }` | Array destructuring plus guard. |
| `if opt is Some(v) { use(v) }` | `is` binds `v` inside `if`. |
| `if r is Err(e) { log(e) }` | Check a `Result` branch. |
| `match e { Circle(radius~) => radius; _ => 0.0 }` | When only one field matters, bind it directly via the label. |

```moonbit
fn first_or_zero(xs : Array[Int]) -> Int {
  guard xs is [first, .. _] else { return 0 }
  first
}

test "is binding" {
  let opt : Int? = Some(3)
  if opt is Some(v) {
    inspect(v, content="3")
  }
}
```

> **Note** {{bad}} — `let Some(x) = opt` is not a valid binding: `let` only accepts **irrefutable** patterns. For refutable destructuring use `match`, `guard ... else`, or `if ... is`.

> **Idiom** {{hot}} — Prefer `match` over nested `if`; putting "constructor + guard" on one line lets readers see every branch condition at a glance.
