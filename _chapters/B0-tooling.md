# 工具链 {#tooling}

`moon` 一个命令覆盖新建、构建、运行、测试、格式化、文档与发布；没有额外的包管理器或构建脚本。

## 常用命令 {#commands}

| 命令 | 说明 |
|---|---|
| `moon new hello` | 新建模块，生成可运行的最小项目。 |
| `moon check` | 类型检查，不产出二进制；最快的内环反馈。 |
| `moon check --target all` | 对所有后端检查。 |
| `moon build` | 构建当前模块。 |
| `moon build --target js --release` | 指定后端与优化模式。 |
| `moon run cmd/main` | 运行可执行包。 |
| `moon test` | 运行全部测试。 |
| `moon test -u` | 更新 `inspect` 快照。 |
| `moon test -p path/to/package` | 只测指定包，可多次指定。 |
| `moon test path/to/file.mbt` | 只运行指定文件中的测试。 |
| `moon test -i 3` | 只运行第 3 个测试；单文件时使用，也支持 `0-2` 这样的左闭右开区间。 |
| `moon fmt` | 格式化代码。 |
| `moon fix` | 应用诊断附带的修复（实验性），可自动迁移部分弃用语法与 API。 |
| `moon info` | 生成 `.mbti` 接口文件，审查 API 变化。 |
| `moon doc --serve` | 本地起文档服务器（默认 127.0.0.1:3000）。 |
| `moon add moonbitlang/x` | 添加依赖并写入 `moon.mod`。 |
| `moon remove moonbitlang/x` | 移除依赖。 |
| `moon tree` | 查看依赖树。 |
| `moon clean` | 清理构建产物。 |
| `moon bench` | 运行基准测试。 |
| `moon coverage analyze` | 分析测试覆盖率。 |
| `moon login` / `moon publish` | 登录并发布到 mooncakes.io。 |
| `moon upgrade` | 升级工具链。 |

## 项目结构 {#anatomy}

```text
hello/
├── moon.mod              # 模块元数据（名称、版本、依赖）
├── moon.pkg              # 根包配置
├── hello.mbt             # 根包源码
├── hello_test.mbt        # 黑盒测试：只能调用公开 API
├── hello_wbtest.mbt      # 白盒测试：可访问包内私有成员
├── cmd/
│   └── main/
│       ├── moon.pkg      # pkgtype(kind: "executable")
│       └── main.mbt      # fn main { ... }
├── src/
│   ├── moon.pkg
│   └── lib.mbt
└── _build/               # 构建产物（勿提交）
```

| 规则 | 说明 |
|---|---|
| 一个目录 = 一个包 | 目录下必须有 `moon.pkg` 才会被识别。 |
| 包名 = 路径 | 依赖里写 `用户名/模块/子目录`，调用时用 `@子目录名.函数()`。 |
| `*_test.mbt` | 黑盒测试，只能看到 `pub` 的 API。 |
| `*_wbtest.mbt` | 白盒测试，可以测试私有实现。 |
| 文件顺序无关 | 同一包内文件顺序不影响编译。 |
| `///\|` 分隔顶层块 | 官方建议用 `///\|` 分隔顶层项，工具可以按块处理。 |

## moon.mod {#moon-mod}

```text
name = "justjavac/hello"
version = "0.1.0"
readme = "README.md"
repository = "https://github.com/justjavac/hello"
license = "Apache-2.0"
keywords = [ "demo" ]
preferred_target = "js"
description = "示例模块"
```

| 字段 | 说明 |
|---|---|
| `name` | 发布名，格式 `用户名/模块名`。 |
| `version` | 语义化版本。 |
| `preferred_target` | `moon run` / `moon test` 的默认后端。 |
| `readme` / `repository` / `license` | 发布页展示的信息。 |
| 依赖 | 用 `moon add` 写入，无需手写版本号。 |

## moon.pkg {#moon-pkg}

```text
import {
  "justjavac/hello/src" @src,
  "moonbitlang/core/env",
}

pkgtype(kind: "executable")
```

| 配置 | 说明 |
|---|---|
| `import { "路径" @别名 }` | 导入包；省略别名时用路径最后一段。 |
| `import { ... } for "test"` | 仅测试可见的依赖。 |
| `pkgtype(kind: "executable")` | 可执行包。 |
| `pkgtype(kind: "foreign_library")` | 导出符号的库。 |
| `options(targets: { ... })` | 按后端筛选源文件。 |
| `warnings = "-unused_value-unused_package"` | 关闭指定警告。 |

## 测试 {#testing}

| 写法 | 说明 |
|---|---|
| `test "name" { ... }` | 具名测试块。 |
| `test { ... }` | 匿名测试块。 |
| `inspect(value, content="期望值")` | 快照断言；`moon test -u` 自动更新。 |
| `inspect(value)` | 先留空，运行 `-u` 填入实际值。 |
| `debug_inspect(value, content=...)` | 用 `Debug` 渲染；数组、`Option`、`Map` 等容器用它。 |
| `@json.json_inspect(value, content={ ... })` | 结构化快照，输出更易读。 |
| `assert_eq(a, b)` | 相等断言，失败时打印两边。 |
| `assert_true(cond)` / `assert_false(cond)` | 布尔断言。 |
| `test "panic ..." { ... }` | 约定：名字以 `panic` 开头表示预期崩溃。 |
| `try Ok(f()) catch { e => Err(e) }` | 测试会抛错的函数。 |

```moonbit
test "inspect" {
  let result = 1 + 1
  inspect(result, content="2")
  assert_eq(result, 2)
  assert_true(result > 1)
}
```

> **提示** — 快照测试让「改行为」变成一次可见的 diff：先 `moon test` 看失败，再 `moon test -u` 接受新值，最后在 code review 里审查这次快照变化。

## 文档与发布 {#docs}

| 写法 / 命令 | 说明 |
|---|---|
| `/// 文档注释` | 生成 API 文档；其中的代码块会被 `moon test` 检查。 |
| `moon doc --serve` | 本地预览文档。 |
| `moon info` | 更新 `.mbti`，检查公开 API 是否意外变化。 |
| `moon login` | 登录 mooncakes.io 账号。 |
| `moon publish` | 发布当前版本。 |
| `moon add 用户/包@0.1.0` | 引用指定版本。 |

> **注意** {{bad}} — 不要把 `_build/` 提交到仓库；构建产物与接口文件都应由 `moon` 重新生成。
