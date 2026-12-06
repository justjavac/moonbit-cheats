# 控制流 {#control}

`if`、`match`、循环全部是**表达式**，可以出现在赋值右侧或作为函数返回值。

## 条件 {#if}

| 示例 | 说明 |
|---|---|
| `if x > 0 { "正" } else { "非正" }` | `if` 表达式返回两个分支的公共类型。 |
| `if a { 1 } else if b { 2 } else { 3 }` | `else if` 链。 |
| `if cond { do_something() }` | 无 `else` 时返回 `Unit`，只能当语句用。 |
| `let x = if cond { 1 } else { 2 }` | 把条件表达式赋给变量。 |
| `guard x > 0 else { return }` | **守卫**：条件不成立时执行 `else` 块；可给替代值，也可用 `return`/`raise` 发散。 |
| `guard opt is Some(v) else { fail("空值") }` | 守卫 + 模式匹配，成功后就地绑定 `v`。 |

```moonbit
fn sign(x : Int) -> String {
  if x > 0 {
    "positive"
  } else if x < 0 {
    "negative"
  } else {
    "zero"
  }
}
```

## 模式匹配 {#match}

| 示例 | 说明 |
|---|---|
| `match x { 0 => "零"; _ => "非零" }` | 基本匹配；分支用换行或 `;` 分隔。 |
| `match opt { Some(v) => v; None => 0 }` | 解构 `Option`。 |
| `match e { Circle(r) => ...; Rect(w, h) => ... }` | 解构枚举构造器。 |
| `match p { { x, y } => x + y }` | 解构结构体字段。 |
| `match xs { [] => 0; [x, .. rest] => x }` | 数组模式；`.. rest` 绑定剩余部分。 |
| `match c { 'a'..='z' => 1; _ => 0 }` | 区间模式。 |
| `match x { A \| B => 1; _ => 0 }` | 或模式，多个模式共享分支。 |
| `Some(x) if x > 0 => x` | 分支守卫，写在 `=>` 之前。 |
| `match t { (a, b) => a + b }` | 元组解构。 |
| `match s { "yes" => true; _ => false }` | 字符串字面量模式。 |

```moonbit
pub(all) enum Shape {
  Circle(radius~ : Double)
  Rect(width~ : Double, height~ : Double)
  Empty
}

fn area(s : Shape) -> Double {
  match s {
    Circle(radius~) => 3.14159 * radius * radius
    Rect(width~, height~) => width * height
    Empty => 0.0
  }
}
```

## 循环 {#loops}

| 示例 | 说明 |
|---|---|
| `for x in xs { ... }` | 遍历数组、Map、字符串、迭代器。 |
| `for i, x in xs { ... }` | 同时拿到下标与元素。 |
| `for i in 0..<n { ... }` | 左闭右开区间；可用于 `for .. in` 与列表推导。 |
| `for i in 0..<=n { ... }` | 递增闭区间（编译器也接受 `0..=n`）。 |
| `for i in n>..0 { ... }` | 降序：不含起点，含终点。 |
| `for i in n>=..0 { ... }` | 降序：含起点与终点。 |
| `[ for x in xs => x * x ]` | 列表推导；`=>` 前可加 `if` 过滤。 |
| `for k, v in map { ... }` | 遍历 Map 的键值对；顺序未定义。 |
| `while cond { ... }` | 条件循环。 |
| `while cond { ... } nobreak { ... }` | `nobreak` 块在循环**正常结束**（未触发 `break`）时执行。 |
| `for i = 0 { ... continue i + 1 ... break i }` | 函数式循环：显式携带状态，`break` 带出结果。 |
| `for i = 0; i < n; i = i + 1 { ... }` | C 风格头部；可用 `,` 携带多个状态。 |
| `for i = 0, sum = 0; i <= n; i = i + 1, sum = sum + i { } nobreak { sum }` | 多状态 + 循环正常结束时的取值。 |
| `break` / `continue` | 跳出 / 继续当前循环；`break value` 让循环表达式返回 `value`。 |
| `outer~: for x in xs { ... break outer~ v } nobreak { default }` | 标签循环；带值 `break` 时需要 `nobreak` 给出未提前退出的结果。 |

```moonbit
test "loops" {
  // 区间循环
  let mut sum = 0
  for i in 0..<10 {
    sum = sum + i
  }
  inspect(sum, content="45")

  // 带下标遍历
  let names = ["a", "b"]
  let mut out = ""
  for i, name in names {
    out = out + "\{i}:\{name};"
  }
  inspect(out, content="0:a;1:b;")

  // 函数式循环：把状态写进循环头
  let total = for i = 0, acc = 0 {
    if i < 5 {
      continue i + 1, acc + i
    } else {
      break acc
    }
  }
  inspect(total, content="10")
}
```

> **注意** — `loop { ... }` 这种无状态的函数式循环已弃用 {{dep}}；需要无限循环时写 `while true { ... }`，需要状态时写 `for state = init { ... }`。

## 提前返回与发散 {#divergence}

| 示例 | 说明 |
|---|---|
| `return` | 从函数返回 `Unit`。 |
| `return value` | 提前返回一个值。 |
| `raise MyError::Bad` | 抛出错误，类型上等价于发散。 |
| `fail("message")` | 抛出通用 `Failure`，常用于测试与原型。 |
| `abort("message")` | 立即终止程序，返回任意类型（`Never`）。 |
| `panic()` | 触发 panic，无参数；测试中把用例命名为 `test "panic ..."` 表示预期崩溃。 |
| `defer cleanup()` | 离开作用域时执行，包括错误、`return`、`break`、`continue`；多个 `defer` 逆序执行。 |
| `errdefer cleanup()` | 仅当作用域抛错或 async 被取消时执行。 |

> **惯用法** {{hot}} — 能用表达式就不用 `return`：`if`/`match`/循环的结果直接作为函数返回值，代码更短且不易漏分支。
