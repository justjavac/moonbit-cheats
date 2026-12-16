# 工具鏈 {#tooling}

`moon` 一個命令涵蓋新建、建置、執行、測試、格式化、文件與發布；沒有額外的套件管理器或建置腳本。

## 常用命令 {#commands}

| 命令 | 說明 |
|---|---|
| `moon new hello` | 新建模組，產生可執行的最小專案。 |
| `moon check` | 型別檢查，不產出二進位檔；最快的內圈回饋。 |
| `moon check --target all` | 對所有後端檢查。 |
| `moon build` | 建置目前模組。 |
| `moon build --target js --release` | 指定後端與最佳化模式。 |
| `moon run cmd/main` | 執行可執行套件。 |
| `moon test` | 執行全部測試。 |
| `moon test -u` | 更新 `inspect` 快照。 |
| `moon test -p path/to/package` | 只測指定套件，可重複指定。 |
| `moon test path/to/file.mbt` | 只執行指定檔案中的測試。 |
| `moon test -i 3` | 只執行第 3 個測試；單檔案時使用，也支援 `0-2` 這類左閉右開區間。 |
| `moon fmt` | 格式化程式碼。 |
| `moon fix` | 套用診斷附帶的修復（實驗性），可自動遷移部分棄用語法與 API。 |
| `moon info` | 產生 `.mbti` 介面檔案，審查 API 變動。 |
| `moon doc --serve` | 本機啟動文件伺服器（預設 127.0.0.1:3000）。 |
| `moon add moonbitlang/x` | 新增相依並寫入 `moon.mod`。 |
| `moon remove moonbitlang/x` | 移除相依。 |
| `moon tree` | 檢視相依樹。 |
| `moon clean` | 清理建置產物。 |
| `moon bench` | 執行基準測試。 |
| `moon coverage analyze` | 分析測試覆蓋率。 |
| `moon login` / `moon publish` | 登入並發布到 mooncakes.io。 |
| `moon upgrade` | 升級工具鏈。 |

## 專案結構 {#anatomy}

```text
hello/
├── moon.mod              # 模組中繼資料（名稱、版本、相依）
├── moon.pkg              # 根套件設定
├── hello.mbt             # 根套件原始碼
├── hello_test.mbt        # 黑箱測試：只能呼叫公開 API
├── hello_wbtest.mbt      # 白箱測試：可存取套件內私有成員
├── cmd/
│   └── main/
│       ├── moon.pkg      # pkgtype(kind: "executable")
│       └── main.mbt      # fn main { ... }
├── src/
│   ├── moon.pkg
│   └── lib.mbt
└── _build/               # 建置產物（勿提交）
```

| 規則 | 說明 |
|---|---|
| 一個目錄 = 一個套件 | 目錄下必須有 `moon.pkg` 才會被辨識。 |
| 套件名稱 = 路徑 | 相依裡寫 `使用者/模組/子目錄`，呼叫時用 `@子目錄.函式()`。 |
| `*_test.mbt` | 黑箱測試，只能看到 `pub` 的 API。 |
| `*_wbtest.mbt` | 白箱測試，可以測試私有實作。 |
| 檔案順序無關 | 同一套件內檔案順序不影響編譯。 |
| `///\|` 分隔頂層區塊 | 官方建議用 `///\|` 分隔頂層項目，工具可以依區塊處理。 |

## moon.mod {#moon-mod}

```text
name = "justjavac/hello"
version = "0.1.0"
readme = "README.md"
repository = "https://github.com/justjavac/hello"
license = "Apache-2.0"
keywords = [ "demo" ]
preferred_target = "js"
description = "範例模組"
```

| 欄位 | 說明 |
|---|---|
| `name` | 發布名稱，格式 `使用者/模組`。 |
| `version` | 語意化版本。 |
| `preferred_target` | `moon run` / `moon test` 的預設後端。 |
| `readme` / `repository` / `license` | 發布頁顯示的資訊。 |
| 相依 | 用 `moon add` 寫入，無須手寫版本號碼。 |

## moon.pkg {#moon-pkg}

```text
import {
  "justjavac/hello/src" @src,
  "moonbitlang/core/env",
}

pkgtype(kind: "executable")
```

| 設定 | 說明 |
|---|---|
| `import { "路径" @别名 }` | 匯入套件；省略別名時用路徑最後一段。 |
| `import { ... } for "test"` | 僅測試可見的相依。 |
| `pkgtype(kind: "executable")` | 可執行套件。 |
| `pkgtype(kind: "foreign_library")` | 匯出符號的函式庫。 |
| `options(targets: { ... })` | 依後端篩選原始碼檔案。 |
| `warnings = "-unused_value-unused_package"` | 關閉指定警告。 |

## 測試 {#testing}

| 寫法 | 說明 |
|---|---|
| `test "name" { ... }` | 具名測試區塊。 |
| `test { ... }` | 匿名測試區塊。 |
| `inspect(value, content="預期值")` | 快照斷言；`moon test -u` 自動更新。 |
| `inspect(value)` | 先留空，執行 `-u` 填入實際值。 |
| `debug_inspect(value, content=...)` | 用 `Debug` 呈現；陣列、`Option`、`Map` 等容器用它。 |
| `@json.json_inspect(value, content={ ... })` | 結構化快照，輸出更易讀。 |
| `assert_eq(a, b)` | 相等斷言，失敗時列印兩邊。 |
| `assert_true(cond)` / `assert_false(cond)` | 布林斷言。 |
| `test "panic ..." { ... }` | 慣例：名稱以 `panic` 開頭表示預期崩潰。 |
| `try Ok(f()) catch { e => Err(e) }` | 測試會拋錯的函式。 |

```moonbit
test "inspect" {
  let result = 1 + 1
  inspect(result, content="2")
  assert_eq(result, 2)
  assert_true(result > 1)
}
```

> **提示** —— 快照測試讓「改行為」變成一次可見的 diff：先 `moon test` 看失敗，再 `moon test -u` 接受新值，最後在 code review 裡審查這次快照變化。

## 文件與發布 {#docs}

| 寫法 / 命令 | 說明 |
|---|---|
| `/// 文件註解` | 產生 API 文件；其中的程式碼區塊會被 `moon test` 檢查。 |
| `moon doc --serve` | 本機預覽文件。 |
| `moon info` | 更新 `.mbti`，檢查公開 API 是否意外變動。 |
| `moon login` | 登入 mooncakes.io 帳號。 |
| `moon publish` | 發布目前版本。 |
| `moon add 使用者/套件@0.1.0` | 引用指定版本。 |

> **注意** {{bad}} —— 不要把 `_build/` 提交到儲存庫；建置產物與介面檔案都應由 `moon` 重新產生。
