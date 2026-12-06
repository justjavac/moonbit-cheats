# Error handling {#errors}

MoonBit uses **checked errors**: a function declares possible errors in its type, and callers must handle or propagate them. There are no implicit exceptions and no `try` prefix.

## Defining and raising {#define}

| Example | Description |
|---|---|
| `suberror MyError` | Define an error type with no payload. |
| `suberror MyError { NotFound(String); Denied }` | Errors with payloads: constructors can carry data. |
| `pub(all) suberror E { ... }` | Export the error type so it can be constructed and matched outside the package. |
| `raise MyError::Denied` | Raise an error; the function signature must declare `raise MyError`. |
| `Error` | The general error type; any `suberror` is automatically promoted to it. |
| `let e : Error = MyError::Denied` | Concrete errors are promoted automatically; when matching, use `_` to catch other error types. |
| `raise Failure("boom")` | Built-in error `Failure(String)`; `fail` is usually preferred. |
| `fail("message")` | Shorthand for raising `Failure`, includes the call site, returns any type (diverges). |
| `abort("message")` | Terminate the process immediately without stack unwinding. |
| `panic()` | Trigger a panic, no arguments; used for unrecoverable program errors. |

## Declaring and propagating {#declare}

| Example | Description |
|---|---|
| `fn f() -> Int raise MyError { ... }` | Declare a concrete error type. |
| `fn f() -> Int raise { ... }` | Omit the error type; equivalent to `raise Error`. |
| `fn f() -> Int noraise { ... }` | Explicitly declare that nothing is raised; higher-order functions use this for error inference. |
| `fn[T] poly(f : () -> T raise?) -> T raise?` | Error polymorphism: the argument decides whether it raises (generic parameters go after `fn`). |
| `let x = f()` | Calling it inside a `raise` function propagates automatically, **no `try` needed**. |
| `fn g() -> Int raise MyError { f() + 1 }` | The caller's signature must cover the callee's errors. |
| `f() catch { _ => 0 }` | Catch in place and provide a default value. |
| `f() catch { MyError::NotFound(k) => 0; _ => -1 }` | Branch on the error constructor. |

```moonbit
pub suberror ParseError {
  Empty
  BadChar(Char)
}

fn parse_digit(c : Char) -> Int raise ParseError {
  if c >= '0' && c <= '9' {
    c.to_int() - '0'.to_int()
  } else {
    raise ParseError::BadChar(c)
  }
}

/// Errors propagate upward automatically: no need to write try.
fn parse_two(a : Char, b : Char) -> Int raise ParseError {
  parse_digit(a) * 10 + parse_digit(b)
}

/// Use guard for preconditions such as invalid arguments.
fn first_digit(cs : Array[Char]) -> Int raise ParseError {
  guard cs.length() > 0 else { raise ParseError::Empty }
  parse_digit(cs[0])
}
```

## Catching and converting {#catch}

| Example | Description |
|---|---|
| `expr catch { pattern => handler }` | Catch an error raised by the expression. |
| `try expr catch { e => ... } noraise { v => ... }` | Full form: handle failure and success separately. |
| `try Ok(expr) catch { e => Err(e) }` | Turn a `raise` expression into a `Result` (replaces the removed `try?`). |
| `try Some(expr) catch { _ => None }` | Convert to `Option` when you only care whether it succeeds. |
| `Result[T, E]` | Pass errors as ordinary values; good for cross-layer APIs. |
| `Ok(v)` / `Err(e)` | Construct a `Result`. |
| `r.unwrap()` | Extract the `Ok` value; panics on `Err`. |
| `r is Ok(_)` / `r is Err(_)` | Test the branch without taking the value. |
| `match r { Ok(v) => ...; Err(e) => ... }` | Handle both branches explicitly. |
| `match e { MyError::_ as x => ...; _ => ... }` | Match only one kind of suberror on an `Error`. |
| `try! f()` | Panic on unexpected errors, for scenarios that cannot fail. |

```moonbit
test "catch" {
  // Fall back in place
  inspect(parse_digit('7') catch { _ => -1 }, content="7")

  // Precondition failed: hits the Empty branch.
  let empty = first_digit([]) catch {
    ParseError::Empty => -2
    _ => -1
  }
  inspect(empty, content="-2")

  // Convert to Result
  let r : Result[Int, ParseError] = try Ok(parse_digit('x')) catch { e => Err(e) }
  inspect(r is Err(_), content="true")

  // Handle success and failure separately
  let doubled = parse_digit('4') catch { _ => 0 } noraise { v => v * 2 }
  inspect(doubled, content="8")
}
```

## Which to use when {#guidance}

| Scenario | Recommendation |
|---|---|
| Recoverable input errors, IO failures | `suberror` + `raise`, or `Result[T, E]` |
| A library's public API needs explicit handling by callers | `Result[T, E]` return value |
| Internal code, prototypes, scripts | `raise` a generic error + `catch { _ => default }` |
| Assertion failure in tests | `fail("...")` or `assert_eq` |
| Unrecoverable broken invariant | `panic()` / `abort()` |

> **Note** {{bad}} — `try?` has been removed from the language {{dep}}; rewrite it as `try Ok(expr) catch { e => Err(e) }`.

> **Idiom** {{hot}} — Define error types as `suberror` enums and put context (key names, positions, invalid characters) in the payload; callers can then branch precisely on the constructor instead of comparing strings.
