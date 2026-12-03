# Async {#async}

`async fn` declares an async function; the call site **needs no `await`**—just write `let v = f()` to get the result.

## Basics {#basics}

| Example | Description |
|---|---|
| `async fn f() -> Int { 1 }` | Declare an async function; the return type is still `Int`. |
| `let v = f()` | Call an async function; the result is `Int` directly, and the compiler awaits automatically. |
| `@async.pause()` | Yield execution and wait for the next scheduling round. |
| `async test "name" { ... }` | Async test, supported by `moon test`. |
| `async fn f() -> Int raise E { ... }` | Async and error declarations can be combined. |
| `f() catch { _ => 0 }` | Error handling for async calls is the same as for synchronous calls. |

```moonbit
async fn fetch(n : Int) -> Int {
  @async.pause()
  n * 2
}

async test "async" {
  let v = fetch(3)
  inspect(v, content="6")
}
```

## Concurrency combinators {#combinators}

| Example | Description |
|---|---|
| `@async.all([f1, f2])` | Run all tasks concurrently, returning a result array in order. |
| `@async.all(tasks, max_concurrency=4)` | Limit the maximum concurrency. |
| `@async.any([f1, f2])` | Return the result of the **first to finish**. |
| `@async.any(tasks, allow_failure=true)` | Allow failing tasks to compete. |
| `@async.now()` | Current timestamp (`Int64`). |
| `@async.is_being_cancelled()` | Whether the current task has been cancelled. |
| `@async.protect_from_cancel(f)` | Mask cancellation during execution. |
| `@async.handle_cancellation(f)` | Turn cancellation into an `Option`: returns `None` when cancelled. |

```moonbit
async test "concurrency" {
  let xs = @async.all([fn() { fetch(1) }, fn() { fetch(2) }])
  inspect(xs, content="[2, 4]")
}
```

## Cancellation {#cancellation}

| Example | Description |
|---|---|
| `@async.is_being_cancelled()` | Poll inside long tasks to exit voluntarily. |
| `@async.handle_cancellation(f)` | Capture cancellation, returns `X?`. |
| `@async.protect_from_cancel(f)` | Critical sections are not allowed to be cancelled. |
| `@async.pause()` | Cancellation usually happens at yield points. |

> **Note** — Cancellation is **cooperative**: a task that never checks `is_being_cancelled()` and never passes through `pause()` will not be interrupted.

> **Idiom** {{hot}} — Write concurrent tasks as `fn() { ... }` closures and pass them to `@async.all`; this is far simpler than maintaining a task queue by hand. Use `max_concurrency` when you need to throttle.
