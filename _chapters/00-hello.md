# 你好，MoonBit {#hello}

MoonBit 是面向云与边缘计算的端到端语言工具链，可编译到 **Wasm**、**Wasm GC**、**JavaScript** 与 **Native** 四种后端。它把代数数据类型、模式匹配、trait、检查式错误处理与 async 放进一套小巧的语法里，并自带构建系统、包管理器、测试与文档工具。

本页是一份**单页速查表**：按主题罗列语法与标准库用法，适合已经会编程、需要快速查找的人。语法以 `moonc 1.0.0-rc1` 为准，关键示例经本地编译验证。

## 三十秒上手 {#quickstart}

```moonbit
fn main {
  println("Hello, MoonBit!")
}
```

```bash
# Linux / macOS
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash

# Windows（PowerShell）
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser; irm https://cli.moonbitlang.com/install/powershell.ps1 | iex
```

```bash
moon new hello      # 创建模块
cd hello
moon run cmd/main   # 运行
moon test           # 跑测试
```

在线试用：{{T}} · 下载与 IDE 配置：{{M /download/}}

## 语言特性 {#features}

- **表达式导向**：`if`、`match`、循环都返回值；函数体最后一个表达式即返回值。
- **默认引用语义**：数组、Map、含 `mut` 字段的结构体按引用传递；原始类型用 `Ref[T]` 显式可变。
- **无生命周期标注**：有 GC，没有所有权系统，学习曲线比 Rust 平缓。
- **检查式错误**：函数用 `raise E` 声明可能抛出的错误，编译器强制调用方处理或继续传播。
- **多后端**：同一模块可混合 native 与 wasm/js 包，共享领域模型。
- **快编译、小体积**：官方基准强调编译速度与 Wasm 产物体积。

## 图例 {#legend}

| 符号 | 含义 |
|---|---|
| {{L language/index.html}} | 链接到**语言参考**（docs.moonbitlang.com） |
| {{T}} | 链接到**在线演练场**（tour.moonbitlang.com） |
| {{A builtin/}} | 链接到**标准库 API**（mooncakes.io） |
| {{P moonbitlang/x}} | 链接到 **mooncakes 包**页面 |
| {{G index.html}} | 链接到**教程** |
| {{D index.html}} | 链接到**工具链文档** |
| {{M}} | 链接到 **MoonBit 官网** |
| {{bad}} | **错误示例**或常见陷阱 |
| {{dep}} | 已**弃用**，新代码不要使用 |
| {{exp}} | **实验性**特性，可能变化 |
| {{hot}} | **推荐**用法 |
| {{note 1}} | 脚注 |

## 本页约定 {#conventions}

- 代码块中的 `...` 表示省略的实现细节。
- `T?` 是 `Option[T]` 的简写，`T` 可以是任意类型。
- 标注 {{exp}} 的内容在不同版本间可能调整；升级工具链后请以 `moon check` 为准。
- 类型名默认 `UpperCamel`，值与函数默认 `lower_snake`，枚举构造器必须大写开头。
