# Coding guidelines {#guides}

This section is **opinion**, not specification: a set of habits that make code shorter, clearer, and faster.

## Idioms {#idiomatic}

| Habit | Why |
|---|---|
| Use expressions instead of `return` | `if`/`match`/loops already have values, so the last line of the function body is the return value. |
| Use `Option[T]` instead of sentinel values | `-1`, `""`, and `null` are all less explicit than `None`. |
| Use `match` for exhaustive branches | The compiler forces coverage of all constructors, so new branches are not missed. |
| Use `guard ... else` for early exit | Put the exceptional path first and keep the main flow flat. |
| Use `suberror` enums for error types | Callers can branch on the constructor instead of matching error strings. |
| Use `StringView` when parsing | `s[a:b]` and `split` do not copy, which suits large inputs. |
| Default public structs to `pub`, and use `pub(all)` only when external construction is needed | Shrinks the API surface and prevents external code from bypassing invariants. |
| Add `#derive(Debug, Eq)` to types | Debug output and comparison are almost always needed. |
| Use labeled arguments when there are many parameters | The call site is readable: `create_window(title="x", width=800)`. |
| One cohesive package per directory | A package is the visibility boundary and the unit of compilation and caching. |

```moonbit
// Recommended: expressions + guard + match
fn classify(x : Int) -> String {
  guard x >= 0 else { return "negative" }
  match x {
    0 => "zero"
    1..=9 => "digit"
    _ => "large"
  }
}
```

## Performance {#performance}

| Advice | Description |
|---|---|
| Use `StringBuilder` for concatenation in loops | `s = s + piece` allocates a new string every time. |
| Use `ArrayView` for large-array traversal | `a[:]` and `a[1:3]` do not copy the underlying data. |
| Use `FixedArray` for fixed-length buffers | Avoids dynamic growth and an extra capacity field. |
| Use `Array` when frequent indexed access is needed | `Map` has hashing overhead and suits sparse keys. |
| Avoid unnecessary `to_string` | String allocation is a common hotspot; do not build messages when the log level is off. |
| Use concrete types instead of generics on hot paths | Generics are monomorphized and usually fine, but over-generalizing increases compiled output. |
| Add `--release` to release builds | Disables debug checks and enables optimizations. |
| Quantify with `moon bench` | Do not optimize on intuition; measure first, then change. |

> **Reminder** — MoonBit arrays and Maps use reference semantics, and function signatures do not copy data; call `copy()` only when you actually need a copy, and do not defensively copy out of habit.

## Common pitfalls {#pitfalls}

| Pitfall | Correct approach |
|---|---|
| Counting "characters" with `s.length()` | Use `s.char_length()`; `length()` counts UTF-16 code units. |
| Consuming the same `Iter` twice | Iterators are single-use; for multiple traversals, `collect()` first. |
| Assuming arrays are copied when passed | Arrays are references; in-function changes affect the caller. |
| Writing `let mut` at the top level | Top-level bindings are immutable; use `Ref` or a struct field. |
| `let Some(x) = opt` | For refutable destructuring use `match` / `guard ... else` / `if ... is`. |
| `42.to_string()` | Integer literal method calls need parentheses: `(42).to_string()`. |
| Ambiguous struct literal type | Add a type annotation or write `Type::{ ... }`. |
| Using `0..<n` outside `for` | Ranges work directly in `for .. in` and list comprehensions; elsewhere, collect them into an array first. |
| Forgetting the `mut` field | Fields are immutable by default; add `mut` at the declaration before modifying. |
| Using integer division as floating point | `7 / 2 == 3`; convert to `Double` first when you need a fraction. |

## Migrating from older versions {#migration}

| Old form {{dep}} | New form |
|---|---|
| `try? expr` | `try Ok(expr) catch { e => Err(e) }` |
| `derive(Show, Eq)` | `#derive(Debug, Eq)` (before the declaration) |
| `fn f[T](x : T)` | `fn[T] f(x : T)` |
| `Map::new()` | `Map([])` |
| `Iter` literal `[("a", 1)]` | `[\|("a", 1)\|]` |
| `Set::new()` | `@hashset.HashSet([])` |
| `StringBuilder::new()` | `StringBuilder()` |
| `s.starts_with(x)` | `s.has_prefix(x)` |
| `s.ends_with(x)` | `s.has_suffix(x)` |
| `s.substring(start=, end=)` | `s[a:b]` |
| `m.size()` | `m.length()` |
| `opt.is_some()` | `opt is Some(_)` |
| `loop { ... }` | `for state = init { ... }` or `while true { ... }` |
| `.to_string()` on a view | `.to_owned()` |

> **Recommendation** — After upgrading the toolchain, run `moon fmt` to normalize formatting, then `moon fix` (experimental) to apply migratable deprecation fixes automatically, then `moon check`, and replace remaining items one by one following the deprecation warnings; `moon explain --diagnostic <id or name>` shows the official explanation for each diagnostic.
