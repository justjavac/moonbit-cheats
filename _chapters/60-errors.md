# 错误处理 {#errors}

MoonBit 用**检查式错误**：函数在类型里声明可能抛出的错误，调用方必须处理或继续传播。没有隐式异常，也没有 `try` 前缀。

## 定义与抛出 {#define}

| 示例 | 说明 |
|---|---|
| `suberror MyError` | 定义无载荷错误类型。 |
| `suberror MyError { NotFound(String); Denied }` | 带载荷的错误：构造器可携带数据。 |
| `pub(all) suberror E { ... }` | 导出错误类型，包外可构造与匹配。 |
| `raise MyError::Denied` | 抛出错误；函数签名必须声明 `raise MyError`。 |
| `Error` | 通用错误类型；任何 `suberror` 都会自动提升到它。 |
| `let e : Error = MyError::Denied` | 具体错误自动提升；匹配时需用 `_` 兜底其他错误类型。 |
| `raise Failure("boom")` | 内置错误 `Failure(String)`；实际更推荐 `fail`。 |
| `fail("message")` | 抛 `Failure` 的简写，带调用位置，返回任意类型（发散）。 |
| `abort("message")` | 立即终止进程，不做栈展开。 |
| `panic()` | 触发 panic，无参数；用于不可恢复的程序错误。 |

## 声明与传播 {#declare}

| 示例 | 说明 |
|---|---|
| `fn f() -> Int raise MyError { ... }` | 声明具体错误类型。 |
| `fn f() -> Int raise { ... }` | 省略错误类型，等价于 `raise Error`。 |
| `fn f() -> Int noraise { ... }` | 明确声明不抛错；高阶函数据此做错误推断。 |
| `fn[T] poly(f : () -> T raise?) -> T raise?` | 错误多态：由实参决定抛或不抛（泛型参数写在 `fn` 后）。 |
| `let x = f()` | 在 `raise` 函数中调用会自动向上传播，**无需 `try`**。 |
| `fn g() -> Int raise MyError { f() + 1 }` | 调用方签名必须覆盖被调用方的错误。 |
| `f() catch { _ => 0 }` | 就地捕获并给出默认值。 |
| `f() catch { MyError::NotFound(k) => 0; _ => -1 }` | 按错误构造器分支处理。 |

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

/// 错误自动向上传播：不需要写 try。
fn parse_two(a : Char, b : Char) -> Int raise ParseError {
  parse_digit(a) * 10 + parse_digit(b)
}

/// 用 guard 处理「参数不合法」这类前置条件。
fn first_digit(cs : Array[Char]) -> Int raise ParseError {
  guard cs.length() > 0 else { raise ParseError::Empty }
  parse_digit(cs[0])
}
```

## 捕获与转换 {#catch}

| 示例 | 说明 |
|---|---|
| `expr catch { pattern => handler }` | 捕获表达式抛出的错误。 |
| `try expr catch { e => ... } noraise { v => ... }` | 完整形式：分别处理失败与成功。 |
| `try Ok(expr) catch { e => Err(e) }` | 把 `raise` 表达式转成 `Result`（取代已移除的 `try?`）。 |
| `try Some(expr) catch { _ => None }` | 只关心成功与否时转成 `Option`。 |
| `Result[T, E]` | 把错误当普通值传递，适合跨层 API。 |
| `Ok(v)` / `Err(e)` | 构造 `Result`。 |
| `r.unwrap()` | 取出 `Ok` 值；`Err` 时 panic。 |
| `r is Ok(_)` / `r is Err(_)` | 判断分支，不取值。 |
| `match r { Ok(v) => ...; Err(e) => ... }` | 显式处理两个分支。 |
| `match e { MyError::_ as x => ...; _ => ... }` | 在 `Error` 上只匹配某一种 suberror。 |
| `try! f()` | 意外错误直接 panic，用于断言不可能失败的场景。 |

```moonbit
test "catch" {
  // 就地兜底
  inspect(parse_digit('7') catch { _ => -1 }, content="7")

  // 前置条件失败：命中 Empty 分支。
  let empty = first_digit([]) catch {
    ParseError::Empty => -2
    _ => -1
  }
  inspect(empty, content="-2")

  // 转成 Result
  let r : Result[Int, ParseError] = try Ok(parse_digit('x')) catch { e => Err(e) }
  inspect(r is Err(_), content="true")

  // 成功与失败分别处理
  let doubled = parse_digit('4') catch { _ => 0 } noraise { v => v * 2 }
  inspect(doubled, content="8")
}
```

## 何时用哪种 {#guidance}

| 场景 | 推荐 |
|---|---|
| 可恢复的输入错误、IO 失败 | `suberror` + `raise`，或 `Result[T, E]` |
| 库的公共 API 需要调用方显式处理 | `Result[T, E]` 返回值 |
| 内部实现、原型、脚本 | `raise` 泛型错误 + `catch { _ => 默认值 }` |
| 测试中的断言失败 | `fail("...")` 或 `assert_eq` |
| 不可恢复的不变量破坏 | `panic()` / `abort()` |

> **注意** {{bad}} — `try?` 已从语言中移除 {{dep}}；请改写为 `try Ok(expr) catch { e => Err(e) }`。

> **惯用法** {{hot}} — 错误类型用 `suberror` 定义成枚举，把上下文（键名、位置、非法字符）放进载荷；调用方就能按构造器精确分支，而不是比较字符串。
