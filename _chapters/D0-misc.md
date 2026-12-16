# 杂项 {#misc}

## 官方资源 {#links}

| 资源 | 地址 |
|---|---|
| 官网与下载 | [moonbitlang.com](https://www.moonbitlang.com) |
| 语言文档 | [docs.moonbitlang.com](https://docs.moonbitlang.com/en/latest/index.html) |
| 在线演练场 | [tour.moonbitlang.com](https://tour.moonbitlang.com) |
| 标准库 API | [mooncakes.io/docs/moonbitlang/core](https://mooncakes.io/docs/moonbitlang/core/) |
| 包仓库 | [mooncakes.io](https://mooncakes.io) |
| 博客与周报 | [moonbitlang.com/blog](https://www.moonbitlang.com/blog/) |
| 标准库源码 | [github.com/moonbitlang/core](https://github.com/moonbitlang/core) |
| Agent 技能 | [github.com/moonbitlang/skills](https://github.com/moonbitlang/skills) |

## 本页信息 {#about}

| 项目 | 说明 |
|---|---|
| 内容 | MoonBit 语法、标准库、工具链与惯用法速查。 |
| 验证 | 关键代码示例在本仓库的 `examples/` 中用 `moon check` / `moon test` 编译验证。 |
| 生成器 | 用 [Fus](https://github.com/justjavac/fus) 构建：`tools/prepare.mbtx` 预处理 `_chapters/` 下四种语言的源文件，Fus 输出 `/`、`/zh-tw/`、`/en/`、`/ja/` 四个页面。 |
| 语言 | 简体中文、繁體中文、English、日本語，可在右上角切换，锚点在各语言间保持一致。 |
| 内容授权 | CC BY-SA 4.0。 |
| 代码授权 | Apache-2.0。 |
| 工具链 | `moonc 1.0.0-rc2`。 |

## 打印与 PDF {#print}

| 操作 | 说明 |
|---|---|
| 点击右上角打印机按钮 | 调用浏览器打印对话框（提示文字为「打印 / 导出 PDF」）；窄屏下在「更多设置」面板中。 |
| 快捷键 <kbd>P</kbd> | 同上。 |
| 目标选择「另存为 PDF」 | 得到 A4 单栏、去掉交互控件的打印版。 |
| 打印样式 | 自动隐藏导航、搜索栏与按钮，页首保留三栏紧凑目录，压缩字号，表格跨页不断行。 |

> **提示** — 打印版按 A4 单栏排版，适合归档与离线查阅；需要双栏小册子时，可在打印对话框里调整缩放与页边距。

## 贡献 {#contributing}

| 方式 | 说明 |
|---|---|
| 报告错误 | 指出章节锚点 + 期望行为 + 实际输出。 |
| 修正内容 | 改对应语言的源文件：简体中文在 `_chapters/*.md`，其余在 `_chapters/{zh-tw,en,ja}/`。改完在 `examples/` 补一个可编译示例。 |
| 新增章节 | 新建 `_chapters/NN-name.md`，用 `# 标题 {#anchor}` 开头即可进入目录；另外三种语言需在各自目录放同名文件。 |
| 本地预览 | 运行 `./build.sh`，然后打开 `public/index.html`。 |
