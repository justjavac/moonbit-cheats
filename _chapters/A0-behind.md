# 幕后 {#behind}

理解这三件事，能解释大部分 MoonBit 的行为：**多后端编译**、**引用语义 + GC**、**语法糖展开**。

## 编译管线 {#pipeline}

| 阶段 | 说明 |
|---|---|
| 源码 | `.mbt` 源文件，按目录组成**包**，按 `moon.mod` 组成**模块**。 |
| 类型检查 | `moon check` 只检查不产码；同时生成 `.mbti` 接口文件。 |
| 单态化 | 泛型在编译期按实际类型展开，运行时没有类型擦除开销。 |
| 后端产码 | 按目标生成 wasm / wasm-gc / js / native / llvm 产物。 |
| 运行 | wasm 用 `moonrun`，js 用 Node/浏览器，native / llvm 直接执行。 |

| 概念 | 对应物 |
|---|---|
| 模块（module） | 一个 `moon.mod`，发布到 mooncakes 的单位。 |
| 包（package） | 一个目录 + `moon.pkg`，是可见性边界。 |
| 接口（`.mbti`） | `moon info` 生成的包公开签名，用于快速审查 API 变化。 |

## 内存模型 {#memory}

| 事实 | 含义 |
|---|---|
| 有 GC | 不需要手写释放，也没有生命周期标注。 |
| 默认引用语义 | 数组、Map、含 `mut` 字段的结构体传入函数后是同一份数据。 |
| 不可变值可被优化复制 | 语义上仍是值，编译器可自行决定复制时机。 |
| `Ref[T]` | 给原始类型（`Int`、`Double` 等）提供可按引用修改的单元格。 |
| 无 null | 用 `Option[T]` / `T?` 表达缺失。 |
| 字符串不可变 | 所有「修改」都返回新 `String`。 |

```moonbit
struct Counter {
  mut value : Int
}

fn bump(c : Counter) -> Unit {
  c.value = c.value + 1 // 修改的是调用方的对象
}

test "reference semantics" {
  let c = Counter::{ value: 0 }
  bump(c)
  inspect(c.value, content="1")
}
```

| 想要的效果 | 写法 |
|---|---|
| 函数内修改调用方的结构体 | 字段声明 `mut`，直接赋值。 |
| 函数内修改调用方的整数 | 参数用 `Ref[Int]`，读写 `r.val`。 |
| 函数内不修改调用方 | 传入副本：`a.copy()`、`a[:].to_owned()`，或构造新值。 |
| 共享可变状态 | `Ref[T]` + 闭包，或含 `mut` 字段的结构体。 |

## 语法糖对照 {#sugar}

| 写法 | 展开为 |
|---|---|
| `a + b` | `Add::add(a, b)` |
| `-a` | `Neg::neg(a)` |
| `a == b` | `Eq::equal(a, b)` |
| `a < b` | `Compare::compare(a, b)` 的结果与 0 比较 |
| `a[i]` | `at(a, i)` |
| `a[i] = v` | `set(a, i, v)` |
| `a[1:3]` | 视图切片（`ArrayView` / `StringView`） |
| `for x in xs` | 调用 `xs.iter()` 并逐个取出 |
| `"\{x}"` | 用 `Show` 把 `x` 渲染进字符串 |
| `x \|> f` | `f(x)` |
| `p.area()` | `Type::area(p)` |
| `S::{ x: 1 }` | 结构体字面量构造 |
| `if c { a } else { b }` | 三元表达式（返回值） |
| `test "name" { ... }` | 注册一个测试用例 |

> **提示** — 遇到「类型不匹配」时，先把语法糖展开成显式调用（例如把 `a + b` 写成 `Add::add(a, b)`），错误信息往往立刻变得清晰。
