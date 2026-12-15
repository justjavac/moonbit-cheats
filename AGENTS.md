# cheats.mbt 项目指南

MoonBit 单页速查表，简体中文 / 繁體中文 / English / 日本語四语言共用一套锚点，由 Fus 构建到 `public/`。

## 常用命令

- `./build.sh` — 依次执行 `moon run --target native tools/prepare.mbtx`、`fus check --root .`、`fus build --root .`
- `cd examples && moon test` — 验证关键示例（当前 14 项）
- `moon check --deny-warn` — CI 使用的静态检查

## 版本与页面元信息约束（重要）

标题下方的 meta 行（例如 `17 章节 · 689 条目 · 更新 2026-12-09 · moonc 1.0.0-rc2 · 页面由 Fus 构建`）由 `tools/prepare.mbtx` 与 `_layouts/base.jinja` 共同生成：

- 章节数、条目数来自 `_chapters/<lang>/*.md`，**禁止手写或硬编码**。
- 日期取构建当天（UTC+8），**禁止写死**；内容或工具链变更后必须重跑 `./build.sh`，否则线上日期会滞后。
- 编译器版本只在 `tools/prepare.mbtx` 的 `compiler_version()` 中维护，模板通过 `ui.yaml` 读取，**禁止在模板里另写一份**。
- meta 行中的 `Fus` 链接指向 `https://fus.justjavac.com/`。
- 中文页面（zh-cn / zh-tw）标题上方**不得**出现英文 kicker `MoonBit Language Cheat Sheet`，仅日语页面保留。
- 当前基线（2026-12-09）：17 章节、689 条目、`moonc 1.0.0-rc2`、Fus `0.2.0`。

升级 MoonBit 工具链后，必须以本机 `moonc -v` 为准同步更新以下位置，再运行 `moon test` 和 `./build.sh`：

1. `tools/prepare.mbtx` 中的 `compiler_version()`
2. `README.md` 中的 `moonc <version>` 说明
3. 四种语言 `_chapters/00-hello.md`、`_chapters/zh-tw/00-hello.md`、`_chapters/en/00-hello.md`、`_chapters/ja/00-hello.md` 中“语法以 … 为准”的句子
4. 四种语言对应的 `D0-misc.md` 工具链表行

Fus 版本必须四处一致：`README.md` 的 `moon install justjavac/fus/fus@<version>`、`.github/workflows/ci.yml`、`.github/workflows/deploy.yml` 的安装版本、本机 `fus --version`。Fus 0.2.0 起 `plugins:` 已弃用，本项目使用 `generate: false` 禁用全部内置生成器。

## 内容维护

- 修改 `_chapters/` 内容时，四种语言的对应章节与 `{#anchor}` 必须保持一致。
- `content/`、`_data/`、`public/` 均为构建产物，不要直接编辑；改源文件后重新构建。

## 提交与推送

- 使用 conventional commits（如 `chore:`、`feat(content):`）。
- 本仓库不在 `D:\jianchang56` 下，GitHub 认证账号固定为 `justjavac`；推送前需切换并验证账号。
