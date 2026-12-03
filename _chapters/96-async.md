# 异步 {#async}

`async fn` 声明异步函数；调用处**不需要 `await`**，直接写 `let v = f()` 即可拿到结果。

## 基本用法 {#basics}

| 示例 | 说明 |
|---|---|
| `async fn f() -> Int { 1 }` | 声明异步函数，返回类型仍是 `Int`。 |
| `let v = f()` | 调用异步函数，结果直接是 `Int`；编译器自动等待。 |
| `@async.pause()` | 让出执行权，等待下一轮调度。 |
| `async test "name" { ... }` | 异步测试，`moon test` 支持。 |
| `async fn f() -> Int raise E { ... }` | 异步 + 错误声明可组合。 |
| `f() catch { _ => 0 }` | 异步调用的错误处理与同步一致。 |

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

## 并发组合 {#combinators}

| 示例 | 说明 |
|---|---|
| `@async.all([f1, f2])` | 并发执行全部任务，按顺序返回结果数组。 |
| `@async.all(tasks, max_concurrency=4)` | 限制最大并发数。 |
| `@async.any([f1, f2])` | 返回**最先完成**的结果。 |
| `@async.any(tasks, allow_failure=true)` | 允许失败的任务参与竞争。 |
| `@async.now()` | 当前时间戳（`Int64`）。 |
| `@async.is_being_cancelled()` | 当前任务是否已被取消。 |
| `@async.protect_from_cancel(f)` | 执行期间屏蔽取消。 |
| `@async.handle_cancellation(f)` | 把取消转成 `Option`：被取消返回 `None`。 |

```moonbit
async test "concurrency" {
  let xs = @async.all([fn() { fetch(1) }, fn() { fetch(2) }])
  inspect(xs, content="[2, 4]")
}
```

## 取消 {#cancellation}

| 写法 | 说明 |
|---|---|
| `@async.is_being_cancelled()` | 在长任务中轮询，主动退出。 |
| `@async.handle_cancellation(f)` | 捕获取消，返回 `X?`。 |
| `@async.protect_from_cancel(f)` | 关键区段不允许被取消。 |
| `@async.pause()` | 取消通常发生在让出点。 |

> **注意** — 取消是**协作式**的：任务不检查 `is_being_cancelled()`、也不经过 `pause()`，就不会被中断。

> **惯用法** {{hot}} — 把并发任务写成 `fn() { ... }` 闭包传给 `@async.all`，比手工维护任务队列简单得多；需要限流时用 `max_concurrency`。
