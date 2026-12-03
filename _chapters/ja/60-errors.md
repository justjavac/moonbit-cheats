# エラー処理 {#errors}

MoonBit は**チェック付きエラー**を採用しています。関数は送出しうるエラーを型に宣言し、呼び出し側は処理するか伝播し続ける必要があります。暗黙の例外も `try` 接頭辞もありません。

## 定義と送出 {#define}

| 例 | 説明 |
|---|---|
| `suberror MyError` | ペイロードなしのエラー型を定義。 |
| `suberror MyError { NotFound(String); Denied }` | ペイロード付きのエラー。コンストラクタがデータを持てる。 |
| `pub(all) suberror E { ... }` | エラー型を公開。パッケージ外から構築とマッチができる。 |
| `raise MyError::Denied` | エラーを送出。関数シグネチャには `raise MyError` を宣言する必要がある。 |
| `Error` | 汎用のエラー型。任意の `suberror` は自動でこれに昇格する。 |
| `let e : Error = MyError::Denied` | 具体的なエラーは自動で昇格する。マッチ時は他のエラー型を `_` で受ける必要がある。 |
| `raise Failure("boom")` | 組み込みエラー `Failure(String)`。実際には `fail` の方が推奨。 |
| `fail("message")` | `Failure` を送出する省略記法。呼び出し位置を持ち、任意の型を返す（発散）。 |
| `abort("message")` | プロセスを即座に終了。スタック展開は行わない。 |
| `panic()` | panic を起こす。引数なし。復旧不能なプログラムエラーに使う。 |

## 宣言と伝播 {#declare}

| 例 | 説明 |
|---|---|
| `fn f() -> Int raise MyError { ... }` | 具体的なエラー型を宣言。 |
| `fn f() -> Int raise { ... }` | エラー型を省略。`raise Error` と等価。 |
| `fn f() -> Int noraise { ... }` | エラーを送出しないことを明示。高階関数はこれをもとにエラー推論を行う。 |
| `fn[T] poly(f : () -> T raise?) -> T raise?` | エラーの多相性。実引数によって送出するかどうかが決まる（ジェネリックパラメータは `fn` の後ろ）。 |
| `let x = f()` | `raise` 関数内での呼び出しは自動で上位へ伝播する。**`try` は不要**。 |
| `fn g() -> Int raise MyError { f() + 1 }` | 呼び出し側のシグネチャは、呼び出される側のエラーをカバーする必要がある。 |
| `f() catch { _ => 0 }` | その場でキャッチし、デフォルト値を与える。 |
| `f() catch { MyError::NotFound(k) => 0; _ => -1 }` | エラーコンストラクタごとに分岐して処理する。 |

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

/// エラーは自動で上位へ伝播する。try は不要。
fn parse_two(a : Char, b : Char) -> Int raise ParseError {
  parse_digit(a) * 10 + parse_digit(b)
}

/// guard で「引数が不正」といった前提条件を処理する。
fn first_digit(cs : Array[Char]) -> Int raise ParseError {
  guard cs.length() > 0 else { raise ParseError::Empty }
  parse_digit(cs[0])
}
```

## キャッチと変換 {#catch}

| 例 | 説明 |
|---|---|
| `expr catch { pattern => handler }` | 式が送出するエラーをキャッチする。 |
| `try expr catch { e => ... } noraise { v => ... }` | 完全な形式。失敗と成功を別々に処理する。 |
| `try Ok(expr) catch { e => Err(e) }` | `raise` 式を `Result` に変換する（削除された `try?` の代替）。 |
| `try Some(expr) catch { _ => None }` | 成功したかどうかだけ関心があるとき `Option` に変換する。 |
| `Result[T, E]` | エラーを通常の値として渡す。レイヤをまたぐ API に向く。 |
| `Ok(v)` / `Err(e)` | `Result` を構築する。 |
| `r.unwrap()` | `Ok` の値を取り出す。`Err` のときは panic。 |
| `r is Ok(_)` / `r is Err(_)` | 分岐を判定し、値は取り出さない。 |
| `match r { Ok(v) => ...; Err(e) => ... }` | 2 つの分岐を明示的に処理する。 |
| `match e { MyError::_ as x => ...; _ => ... }` | `Error` 上で特定の suberror だけをマッチする。 |
| `try! f()` | 想定外のエラーはそのまま panic。失敗しえない場面の表明に使う。 |

```moonbit
test "catch" {
  // その場でフォールバック
  inspect(parse_digit('7') catch { _ => -1 }, content="7")

  // 前提条件の失敗：Empty 分岐に入る。
  let empty = first_digit([]) catch {
    ParseError::Empty => -2
    _ => -1
  }
  inspect(empty, content="-2")

  // Result に変換
  let r : Result[Int, ParseError] = try Ok(parse_digit('x')) catch { e => Err(e) }
  inspect(r is Err(_), content="true")

  // 成功と失敗を別々に処理
  let doubled = parse_digit('4') catch { _ => 0 } noraise { v => v * 2 }
  inspect(doubled, content="8")
}
```

## どれを使うか {#guidance}

| 場面 | 推奨 |
|---|---|
| 復旧可能な入力エラー、IO の失敗 | `suberror` + `raise`、または `Result[T, E]` |
| ライブラリの公開 API で呼び出し側に明示的な処理を求める | `Result[T, E]` の戻り値 |
| 内部実装、プロトタイプ、スクリプト | `raise` の汎用エラー + `catch { _ => 默认值 }` |
| テストでのアサーション失敗 | `fail("...")` または `assert_eq` |
| 復旧不能な不変条件の破壊 | `panic()` / `abort()` |

> **注意** {{bad}} — `try?` は言語から削除されました {{dep}}。`try Ok(expr) catch { e => Err(e) }` に書き換えてください。

> **慣用法** {{hot}} — エラー型は `suberror` で enum として定義し、コンテキスト（キー名、位置、不正な文字）をペイロードに入れてください。呼び出し側は文字列を比較するのではなく、コンストラクタで正確に分岐できます。
