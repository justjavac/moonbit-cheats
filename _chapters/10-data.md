# 数据结构 {#data}

MoonBit 用 `struct`、`enum`、`type` 三个关键字定义全部具名类型；没有 class、继承与 null。

## 定义类型 {#type-defs}

| 示例 | 说明 |
|---|---|
| `struct S { x : Int; y : String }` | 定义**结构体**，字段默认不可变。 |
| `struct S { mut x : Int }` | `mut` 字段可在原值上修改；含 `mut` 字段的结构体按引用传递。 |
| `struct P(Int, String)` | **元组结构体**，用 `.0`、`.1` 访问；适合做轻量包装。 |
| `struct H((Int) -> Unit)` | 单字段 newtype，常用于给函数类型一个名字。 |
| `struct S {}` | 空结构体；用 `S::{}` 构造（`{}` 会被解析为空 Map）。 |
| `pub struct S { x : Int }` | 包外**可读、可模式匹配**，但不能构造。 |
| `pub(all) struct S { x : Int }` | 包外**可读且可构造**；需要外部 `S::{ x: 1 }` 时用它。 |
| `enum E { A; B(Int); C(x~ : Int) }` | 定义**枚举**（代数数据类型）：无参、位置参数、带标签参数三种构造器。 |
| `enum E[T] { Leaf(T); Node(E[T], E[T]) }` | 泛型递归枚举，构造器必须大写开头。 |
| `#derive(Debug, Eq, Compare)` | 在类型声明**之前**派生 trait 实现。 |
| `type UserId = Int` | 类型别名，零运行时开销；与 `Int` 完全等价，不能当独立类型用。 |
| `priv struct S` | 显式私有（包内可见）；顶层声明默认就是私有。 |

```moonbit
#derive(Debug, Eq, Compare)
pub(all) struct Point {
  x : Int
  mut y : Int
}

pub(all) enum Shape {
  Circle(radius~ : Double)
  Rect(width~ : Double, height~ : Double)
  Empty
}
```

## 绑定与常量 {#bindings}

| 示例 | 说明 |
|---|---|
| `let x = 1` | 不可变绑定；类型通常可推断。 |
| `let mut y = 2`<br>`y = y + 1` | 可变绑定，**只允许局部变量**；全局与字段需显式 `mut`。 |
| `let x : Int64 = 1` | 显式类型标注；整数字面量按目标类型重载。 |
| `let (a, b) = (1, 2)` | 元组解构绑定。 |
| `let Some(x) = opt` {{bad}} | 不可失败的模式不能直接绑定，请用 `match` 或 `guard`。 |
| `const PI : Double = 3.14159` | 编译期常量，必须标注类型。 |
| `let greeting : String = "hi"` | 顶层不可变全局值，一般需要类型标注。 |
| `let mut counter : Int = 0` {{bad}} | 顶层 `let` 不能 `mut`；需要可变状态请用 `Ref` 或结构体字段。 |

## 构造与访问 {#construct}

| 示例 | 说明 |
|---|---|
| `Point::{ x: 1, y: 2 }` | 构造结构体；`Type::` 前缀在类型已知时可省略。 |
| `{ x: 1, y: 2 }` | 目标类型已知时的简写（函数参数、返回值、标注过的 `let`）。 |
| `Point::{ ..p, y: 3 }` | **结构体更新**：复制 `p` 的其余字段，覆盖 `y`。 |
| `p.x` | 命名字段访问。 |
| `p.0` | 元组结构体的位置字段访问。 |
| `p.y = 3` | 仅当字段声明为 `mut` 且 `p` 可写时合法。 |
| `Shape::Circle(radius=1.0)` | 枚举构造器；带标签参数用 `名字=` 或 `名字~`。 |
| `Shape::Empty` | 无参构造器就是一个值。 |
| `(1, "a")` | 元组；元素类型可不同。 |
| `()` | 单位值，也是单位类型；函数无返回值时返回它。 |
| `[1, 2, 3]` | 数组字面量，类型 `Array[Int]`。 |
| `{ "a": 1, "b": 2 }` | Map 字面量，类型 `Map[String, Int]`。 |
| `Ref(0)` | 可变单元格；用 `r.val` 读写。 |

## 内置类型 {#builtin-types}

| 类型 | 说明 |
|---|---|
| `Int` | 32 位有符号整数（`Int32` 的别名）。 |
| `Int64` / `UInt64` | 64 位整数。 |
| `UInt` | 32 位无符号整数（`UInt32`）。 |
| `Int16` / `UInt16` | 16 位整数。 |
| `Byte` | 8 位无符号字节。 |
| `Double` / `Float` | 64 位 / 32 位浮点数。 |
| `Bool` | `true` / `false`。 |
| `Char` | Unicode 标量值；字面量 `'a'`、`'\n'`、`'中'`。 |
| `String` | **不可变 UTF-16** 字符串；`s[i]` 返回 code unit（`UInt16`）。 |
| `StringView` | 字符串切片视图，`s[:]` 获得，零拷贝。 |
| `Bytes` / `BytesView` | 不可变字节序列与视图，字面量 `b"abc"`。 |
| `Array[T]` | 可变长数组，引用语义。 |
| `FixedArray[T]` | 定长数组，创建后长度不变。 |
| `ArrayView[T]` | 数组视图，`a[:]` 或 `a[1:3]` 获得。 |
| `Map[K, V]` | 哈希表；遍历顺序未定义，不要依赖插入顺序。 |
| `Set[T]` | 哈希集合，来自 `moonbitlang/core/hashset`，写作 `@hashset.HashSet[T]`。 |
| `Option[T]` / `T?` | `Some(v)` 或 `None`，取代 null。 |
| `Result[T, E]` | `Ok(v)` 或 `Err(e)`，用于显式错误值。 |
| `Unit` | 单位类型，值写作 `()`。 |
| `Ref[T]` | 可变引用单元格，用于让原始类型可按引用修改。 |

> **注意** {{bad}} — `String` 是 UTF-16，`s.length()` 数的是 **code unit** 而不是字符数；emoji 等增补平面字符占两个 code unit。要按字符计数用 `s.char_length()`。
