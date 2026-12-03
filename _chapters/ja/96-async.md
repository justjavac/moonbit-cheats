# 非同期 {#async}

`async fn` は非同期関数を宣言します。呼び出し側に **`await` は不要**で、`let v = f()` とそのまま書けば結果が得られます。

## 基本用法 {#basics}

| 例 | 説明 |
|---|---|
| `async fn f() -> Int { 1 }` | 非同期関数を宣言。戻り値の型は依然として `Int`。 |
| `let v = f()` | 非同期関数を呼び出す。結果はそのまま `Int` で、コンパイラが自動で待機する。 |
| `@async.pause()` | 実行権を譲り、次のスケジューリングを待つ。 |
| `async test "name" { ... }` | 非同期テスト。`moon test` がサポートする。 |
| `async fn f() -> Int raise E { ... }` | 非同期 + エラー宣言を組み合わせられる。 |
| `f() catch { _ => 0 }` | 非同期呼び出しのエラー処理は同期と同じ。 |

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

## 並行の組み合わせ {#combinators}

| 例 | 説明 |
|---|---|
| `@async.all([f1, f2])` | すべてのタスクを並行実行し、順序どおりに結果の配列を返す。 |
| `@async.all(tasks, max_concurrency=4)` | 最大同時実行数を制限。 |
| `@async.any([f1, f2])` | **最初に完了した**結果を返す。 |
| `@async.any(tasks, allow_failure=true)` | 失敗を許すタスクも競争に参加させる。 |
| `@async.now()` | 現在のタイムスタンプ（`Int64`）。 |
| `@async.is_being_cancelled()` | 現在のタスクがすでにキャンセルされているか。 |
| `@async.protect_from_cancel(f)` | 実行中はキャンセルを遮蔽する。 |
| `@async.handle_cancellation(f)` | キャンセルを `Option` に変換。キャンセルされたら `None` を返す。 |

```moonbit
async test "concurrency" {
  let xs = @async.all([fn() { fetch(1) }, fn() { fetch(2) }])
  inspect(xs, content="[2, 4]")
}
```

## キャンセル {#cancellation}

| 書き方 | 説明 |
|---|---|
| `@async.is_being_cancelled()` | 長いタスク内でポーリングし、自発的に抜ける。 |
| `@async.handle_cancellation(f)` | キャンセルを捕捉し、`X?` を返す。 |
| `@async.protect_from_cancel(f)` | クリティカルセクションはキャンセルさせない。 |
| `@async.pause()` | キャンセルは通常、譲り合い点で発生する。 |

> **注意** — キャンセルは**協調的**です。タスクが `is_being_cancelled()` を検査せず、`pause()` も通らなければ、中断されません。

> **慣用法** {{hot}} — 並行タスクを `fn() { ... }` クロージャとして `@async.all` に渡すと、手作業でタスクキューを管理するよりずっと簡単です。スロットリングが必要なときは `max_concurrency` を使ってください。
