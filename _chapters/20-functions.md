# 函数与行为 {#functions}

函数是 MoonBit 的基本组织单位：顶层函数、方法、闭包共用同一套 `fn` 语法。

## 定义函数 {#fn-defs}

| 示例 | 说明 |
|---|---|
| `fn f(x : Int) -> Int { x + 1 }` | 普通函数；最后一个表达式即返回值。 |
| `fn f() -> Unit { }` | 无返回值；`-> Unit` 可省略。 |
| `fn main { }` | 程序入口，无参数、无返回值。 |
| `pub fn f() -> Int { 1 }` | 导出到包外；默认是 `priv`。 |
| `fn[T] id(x : T) -> T { x }` | **泛型参数写在 `fn` 之后**，不是函数名之后。 |
| `fn[A, B] pair(a : A, b : B) -> (A, B) { (a, b) }` | 多个类型参数。 |
| `fn[T : Show + Eq] f(x : T) -> Unit { }` | 带 trait 约束的泛型。 |
| `fn f(x~ : Int) -> Int { x }` | **必填标签参数**，调用时必须写 `x=`。 |
| `fn f(x? : Int = 0) -> Int { x }` | **可选标签参数**，带默认值。 |
| `fn f(x : Int, y? : Int = 1) -> Int { x + y }` | 位置参数与标签参数可混用，标签参数在后。 |
| `fn f() -> Int raise MyError { ... }` | 声明可能抛出 `MyError`；错误自动向上传播。 |
| `fn f() -> Int raise { ... }` | 不关心具体错误类型时，只写 `raise`。 |
| `async fn f() -> Int { ... }` | 异步函数；调用处无需 `await`，直接得到结果。 |
| `extern "C" fn f(x : Int) -> Int = "sym"` | 外部函数声明，见 [FFI](#ffi)。 |
| `fn f() -> Int { return 1 }` | `return` 用于提前返回；末尾表达式不必写 `return`。 |

```moonbit
/// 计算阶乘；`///` 注释会进入文档并参与测试。
pub fn factorial(n : Int) -> Int {
  if n <= 1 {
    1
  } else {
    n * factorial(n - 1)
  }
}
```

> 顶层函数**默认相互递归**，无需前置声明；局部 `fn` 也可以递归。

## 调用与标签参数 {#calls}

| 示例 | 说明 |
|---|---|
| `f(1, 2)` | 位置参数调用。 |
| `f(x=1, y=2)` | 标签参数可按任意顺序给出。 |
| `f(x~, y~)` | 简写：`x=x, y=y`，同名变量直接传入。 |
| `f(1)` | 省略带默认值的可选参数。 |
| `p.area()` | 方法调用语法；等价于 `Shape::area(p)`。 |
| `Shape::area(p)` | 显式限定调用，避免与同名方法混淆。 |
| `xs.map(fn(x) { x * 2 })` | 把闭包作为值传入。 |
| `xs.map(double)` | 具名函数同样是一等值。 |
| `expr \|> f` | 管道：把左侧结果作为右侧函数的第一个参数。 |
| `expr \|> x => { x + 1 }` | 管道配合匿名函数；`x => expr` 是闭包的简写。 |

## 方法与 trait 实现 {#methods}

| 示例 | 说明 |
|---|---|
| `fn Type::method(self : Type) -> Int { ... }` | 为类型添加**固有方法**，可用 `value.method()` 调用。 |
| `fn Type::new(x : Int) -> Type { ... }` | 关联函数（无 `self`），用 `Type::new(1)` 调用。 |
| `impl Trait for Type with method(self) { ... }` | 实现 trait 的**一个**方法；多个方法要写多个 `impl` 块。 |
| `pub impl Trait for Type with method(self) { ... }` | 导出 trait 实现，包外泛型代码才能用。 |
| `pub extend Type with Trait::{method}` | 把 trait 方法**提升**为方法调用语法（`value.method()`）。 |
| `impl Add for Vec with add(self, other) { ... }` | 运算符重载，见 [泛型与 trait](#generics)。 |

```moonbit
pub(all) struct Rect {
  width : Double
  height : Double
}

/// 固有方法：第一个参数是 self。
pub fn Rect::area(self : Rect) -> Double {
  self.width * self.height
}

/// 关联函数：没有 self。
pub fn Rect::square(side : Double) -> Rect {
  { width: side, height: side }
}

test "methods" {
  let r = Rect::square(2.0)
  inspect(r.area(), content="4")
}
```

## 闭包 {#closures}

| 示例 | 说明 |
|---|---|
| `fn(x) { x * 2 }` | 匿名函数；参数类型可推断。 |
| `fn(x : Int) -> Int { x * 2 }` | 完整标注的匿名函数。 |
| `x => x * 2` | 单表达式简写，常用于 `\|>` 与高阶函数。 |
| `let f = fn(x) { x + 1 }` | 闭包是值，可绑定、传参、返回。 |
| `fn() { counter.val = counter.val + 1 }` | 闭包捕获外层变量；被捕获的可变状态用 `Ref`。 |

```moonbit
test "closures" {
  let double = fn(x : Int) -> Int { x * 2 }
  debug_inspect([1, 2, 3].map(double), content="[2, 4, 6]")
  debug_inspect([1, 2, 3].map(x => x + 1), content="[2, 3, 4]")
}
```

## 特殊函数 {#special-fns}

| 示例 | 说明 |
|---|---|
| `test "name" { ... }` | 测试块，`moon test` 收集并运行。 |
| `test { ... }` | 匿名测试块，名字自动生成。 |
| `async test "name" { ... }` | 异步测试。 |
| `fn main { ... }` | 可执行包入口，配合 `pkgtype(kind: "executable")`。 |
| `test "bench ..." (b : @bench.T) { b.bench(...) }` | 基准测试：导入 `moonbitlang/core/bench`，用 `moon bench` 运行（`moon test` 不运行）。 |
| `extern "js" fn f() -> Int = "() => 1"` | JS 后端 FFI，函数体是 JavaScript 源码。 |
| `extern "C" fn f(x : Int) -> Int = "c_symbol"` | Native 后端 FFI。 |

> **陷阱** {{bad}} — 顶层函数默认相互递归，局部 `fn` 也可以自递归；但**局部函数之间不能相互递归**。遇到「未绑定标识符」时，把其中一个改成顶层函数即可。
