# 錯誤處理 {#errors}

MoonBit 用**檢查式錯誤**：函式在型別裡宣告可能拋出的錯誤，呼叫端必須處理或繼續傳播。沒有隱式例外，也沒有 `try` 前綴。

## 定義與拋出 {#define}

| 範例 | 說明 |
|---|---|
| `suberror MyError` | 定義無載荷錯誤型別。 |
| `suberror MyError { NotFound(String); Denied }` | 帶載荷的錯誤：建構子可攜帶資料。 |
| `pub(all) suberror E { ... }` | 匯出錯誤型別，套件外可建構與匹配。 |
| `raise MyError::Denied` | 拋出錯誤；函式簽章必須宣告 `raise MyError`。 |
| `Error` | 通用錯誤型別；任何 `suberror` 都會自動提升到它。 |
| `let e : Error = MyError::Denied` | 具體錯誤自動提升；匹配時需用 `_` 兜底其他錯誤型別。 |
| `raise Failure("boom")` | 內建錯誤 `Failure(String)`；實務上更推薦 `fail`。 |
| `fail("message")` | 拋出 `Failure` 的簡寫，帶呼叫位置，回傳任意型別（發散）。 |
| `abort("message")` | 立即終止行程，不做堆疊展開。 |
| `panic()` | 觸發 panic，無參數；用於不可復原的程式錯誤。 |

## 宣告與傳播 {#declare}

| 範例 | 說明 |
|---|---|
| `fn f() -> Int raise MyError { ... }` | 宣告具體錯誤型別。 |
| `fn f() -> Int raise { ... }` | 省略錯誤型別，等價於 `raise Error`。 |
| `fn f() -> Int noraise { ... }` | 明確宣告不拋錯；高階函式據此做錯誤推斷。 |
| `fn[T] poly(f : () -> T raise?) -> T raise?` | 錯誤多型：由實參決定拋或不拋（泛型參數寫在 `fn` 後）。 |
| `let x = f()` | 在 `raise` 函式中呼叫會自動向上傳播，**無須 `try`**。 |
| `fn g() -> Int raise MyError { f() + 1 }` | 呼叫端簽章必須涵蓋被呼叫端的錯誤。 |
| `f() catch { _ => 0 }` | 就地擷取並給出預設值。 |
| `f() catch { MyError::NotFound(k) => 0; _ => -1 }` | 依錯誤建構子分支處理。 |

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

/// 錯誤自動向上傳播：不需要寫 try。
fn parse_two(a : Char, b : Char) -> Int raise ParseError {
  parse_digit(a) * 10 + parse_digit(b)
}

/// 用 guard 處理「參數不合法」這類前置條件。
fn first_digit(cs : Array[Char]) -> Int raise ParseError {
  guard cs.length() > 0 else { raise ParseError::Empty }
  parse_digit(cs[0])
}
```

## 擷取與轉換 {#catch}

| 範例 | 說明 |
|---|---|
| `expr catch { pattern => handler }` | 擷取運算式拋出的錯誤。 |
| `try expr catch { e => ... } noraise { v => ... }` | 完整形式：分別處理失敗與成功。 |
| `try Ok(expr) catch { e => Err(e) }` | 把 `raise` 運算式轉成 `Result`（取代已移除的 `try?`）。 |
| `try Some(expr) catch { _ => None }` | 只關心成功與否時轉成 `Option`。 |
| `Result[T, E]` | 把錯誤當普通值傳遞，適合跨層 API。 |
| `Ok(v)` / `Err(e)` | 建構 `Result`。 |
| `r.unwrap()` | 取出 `Ok` 值；`Err` 時 panic。 |
| `r is Ok(_)` / `r is Err(_)` | 判斷分支，不取值。 |
| `match r { Ok(v) => ...; Err(e) => ... }` | 明確處理兩個分支。 |
| `match e { MyError::_ as x => ...; _ => ... }` | 在 `Error` 上只匹配某一種 suberror。 |
| `try! f()` | 意外錯誤直接 panic，用於斷言不可能失敗的場景。 |

```moonbit
test "catch" {
  // 就地兜底
  inspect(parse_digit('7') catch { _ => -1 }, content="7")

  // 前置條件失敗：命中 Empty 分支。
  let empty = first_digit([]) catch {
    ParseError::Empty => -2
    _ => -1
  }
  inspect(empty, content="-2")

  // 轉成 Result
  let r : Result[Int, ParseError] = try Ok(parse_digit('x')) catch { e => Err(e) }
  inspect(r is Err(_), content="true")

  // 成功與失敗分別處理
  let doubled = parse_digit('4') catch { _ => 0 } noraise { v => v * 2 }
  inspect(doubled, content="8")
}
```

## 何時用哪種 {#guidance}

| 場景 | 推薦 |
|---|---|
| 可復原的輸入錯誤、IO 失敗 | `suberror` + `raise`，或 `Result[T, E]` |
| 函式庫的公開 API 需要呼叫端明確處理 | `Result[T, E]` 回傳值 |
| 內部實作、原型、指令碼 | `raise` 泛型錯誤 + `catch { _ => 預設值 }` |
| 測試中的斷言失敗 | `fail("...")` 或 `assert_eq` |
| 不可復原的不變量破壞 | `panic()` / `abort()` |

> **注意** {{bad}} —— `try?` 已從語言中移除 {{dep}}；請改寫為 `try Ok(expr) catch { e => Err(e) }`。

> **慣用法** {{hot}} —— 錯誤型別用 `suberror` 定義成列舉，把上下文（鍵名、位置、非法字元）放進載荷；呼叫端就能依建構子精確分支，而不是比較字串。
