# 非同步 {#async}

`async fn` 宣告非同步函式；呼叫端**不需要 `await`**，直接寫 `let v = f()` 即可拿到結果。

## 基本用法 {#basics}

| 範例 | 說明 |
|---|---|
| `async fn f() -> Int { 1 }` | 宣告非同步函式，回傳型別仍是 `Int`。 |
| `let v = f()` | 呼叫非同步函式，結果直接是 `Int`；編譯器自動等待。 |
| `@async.pause()` | 讓出執行權，等待下一輪排程。 |
| `async test "name" { ... }` | 非同步測試，`moon test` 支援。 |
| `async fn f() -> Int raise E { ... }` | 非同步 + 錯誤宣告可組合。 |
| `f() catch { _ => 0 }` | 非同步呼叫的錯誤處理與同步一致。 |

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

## 並行組合 {#combinators}

| 範例 | 說明 |
|---|---|
| `@async.all([f1, f2])` | 並行執行全部任務，依序回傳結果陣列。 |
| `@async.all(tasks, max_concurrency=4)` | 限制最大並行數。 |
| `@async.any([f1, f2])` | 回傳**最先完成**的結果。 |
| `@async.any(tasks, allow_failure=true)` | 允許失敗的任務參與競爭。 |
| `@async.now()` | 目前時間戳記（`Int64`）。 |
| `@async.is_being_cancelled()` | 目前任務是否已被取消。 |
| `@async.protect_from_cancel(f)` | 執行期間屏蔽取消。 |
| `@async.handle_cancellation(f)` | 把取消轉成 `Option`：被取消回傳 `None`。 |

```moonbit
async test "concurrency" {
  let xs = @async.all([fn() { fetch(1) }, fn() { fetch(2) }])
  inspect(xs, content="[2, 4]")
}
```

## 取消 {#cancellation}

| 寫法 | 說明 |
|---|---|
| `@async.is_being_cancelled()` | 在長任務中輪詢，主動離開。 |
| `@async.handle_cancellation(f)` | 擷取取消，回傳 `X?`。 |
| `@async.protect_from_cancel(f)` | 關鍵區段不允許被取消。 |
| `@async.pause()` | 取消通常發生在讓出點。 |

> **注意** —— 取消是**協作式**的：任務不檢查 `is_being_cancelled()`、也不經過 `pause()`，就不會被中斷。

> **慣用法** {{hot}} —— 把並行任務寫成 `fn() { ... }` 閉包傳給 `@async.all`，比手工維護任務佇列簡單得多；需要限流時用 `max_concurrency`。
