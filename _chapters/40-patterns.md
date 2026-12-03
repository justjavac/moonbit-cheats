# 模式匹配 {#patterns}

模式出现在 `match` 分支、`guard`、`let` 解构与 `is` 表达式中。编译器检查**穷尽性**：漏掉分支会直接报错。

## 模式速查 {#pattern-kinds}

| 模式 | 说明 |
|---|---|
| `_` | 通配符，匹配任何值且不绑定。 |
| `x` | 变量模式，绑定整个值（小写开头）。 |
| `42` / `"ok"` / `'a'` / `true` | 字面量模式。 |
| `Some(x)` / `None` | `Option` 构造器模式。 |
| `Ok(v)` / `Err(e)` | `Result` 构造器模式。 |
| `Circle(radius~)` | 枚举构造器 + **标签字段**解构。 |
| `Circle(radius=r)` | 同上，显式写字段名。 |
| `Rect(w, h)` | 位置参数构造器解构。 |
| `Empty` | 无参构造器模式。 |
| `{ x, y }` | 结构体字段解构，字段名即绑定名。 |
| `{ x, .. }` | 只取部分字段，其余忽略。 |
| `(a, b)` | 元组解构。 |
| `[]` / `[x]` / `[x, .. rest]` | 数组模式；`.. rest` 绑定剩余切片（`ArrayView`）。 |
| `[first, .. _middle, last]` | 同时取首尾，中间忽略。 |
| `A \| B` | 或模式，多个模式共享一个分支。 |
| `'a'..='z'` | 区间模式（字符、整数）。 |
| `pat if cond` | 分支守卫：先匹配再判断条件。 |
| `x is Some(_)` | `is` 表达式，返回 `Bool`，可直接用于 `if`/`guard`。 |

## 在 match 中使用 {#match-patterns}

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

## 解构与守卫 {#destructure}

| 写法 | 说明 |
|---|---|
| `let (a, b) = (1, 2)` | 元组解构，必须穷尽。 |
| `guard p is { x, y } else { return }` | 结构体解构 + 守卫，失败时提前退出。 |
| `guard xs is [first, .. rest] else { ... }` | 数组解构 + 守卫。 |
| `if opt is Some(v) { use(v) }` | `is` 在 `if` 中绑定 `v`。 |
| `if r is Err(e) { log(e) }` | 检查 `Result` 分支。 |
| `match e { Circle(radius~) => radius; _ => 0.0 }` | 只关心一个字段时直接用标签绑定。 |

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

> **注意** {{bad}} — `let Some(x) = opt` 不是合法绑定：`let` 只接受**不可失败**的模式。可失败的解构请用 `match`、`guard ... else` 或 `if ... is`。

> **惯用法** {{hot}} — 优先用 `match` 而不是嵌套 `if`；把「构造器 + 守卫」写在同一行，读者能一次看清所有分支条件。
