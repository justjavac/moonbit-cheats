# 雜項 {#misc}

## 官方資源 {#links}

| 資源 | 位址 |
|---|---|
| 官網與下載 | [moonbitlang.com](https://www.moonbitlang.com) |
| 語言文件 | [docs.moonbitlang.com](https://docs.moonbitlang.com/en/latest/index.html) |
| 線上演練場 | [tour.moonbitlang.com](https://tour.moonbitlang.com) |
| 標準函式庫 API | [mooncakes.io/docs/moonbitlang/core](https://mooncakes.io/docs/moonbitlang/core/) |
| 套件儲存庫 | [mooncakes.io](https://mooncakes.io) |
| 部落格與週報 | [moonbitlang.com/blog](https://www.moonbitlang.com/blog/) |
| 標準函式庫原始碼 | [github.com/moonbitlang/core](https://github.com/moonbitlang/core) |
| Agent 技能 | [github.com/moonbitlang/skills](https://github.com/moonbitlang/skills) |

## 本頁資訊 {#about}

| 專案 | 說明 |
|---|---|
| 內容 | MoonBit 語法、標準函式庫、工具鏈與慣用法速查。 |
| 驗證 | 關鍵程式碼範例在本儲存庫的 `examples/` 中用 `moon check` / `moon test` 編譯驗證。 |
| 產生器 | 用 [Fus](https://github.com/justjavac/fus) 建置：`tools/prepare.mbtx` 預處理 `_chapters/` 下四種語言的原始檔，Fus 輸出 `/`、`/zh-tw/`、`/en/`、`/ja/` 四個頁面。 |
| 語言 | 简体中文、繁體中文、English、日本語，可在右上角切換，錨點在各語言間保持一致。 |
| 內容授權 | CC BY-SA 4.0。 |
| 程式碼授權 | Apache-2.0。 |
| 工具鏈 | `moonc 1.0.0-rc2`。 |

## 列印與 PDF {#print}

| 操作 | 說明 |
|---|---|
| 點擊右上角印表機按鈕 | 呼叫瀏覽器列印對話框（提示文字為「列印／匯出 PDF」）；窄螢幕下在「更多設定」面板中。 |
| 快速鍵 <kbd>P</kbd> | 同上。 |
| 目標選擇「另存為 PDF」 | 得到 A4 單欄、去掉互動控制項的列印版。 |
| 列印樣式 | 自動隱藏導覽、搜尋列與按鈕，頁首保留三欄精簡目錄，壓縮字級，表格跨頁不斷行。 |

> **提示** —— 列印版依 A4 單欄排版，適合歸檔與離線查閱；需要雙欄小冊子時，可在列印對話框裡調整縮放與頁邊距。

## 貢獻 {#contributing}

| 方式 | 說明 |
|---|---|
| 回報錯誤 | 指出章節錨點 + 期望行為 + 實際輸出。 |
| 修正內容 | 改對應語言的原始檔：簡體中文在 `_chapters/*.md`，其餘在 `_chapters/{zh-tw,en,ja}/`。改完在 `examples/` 補一個可編譯範例。 |
| 新增章節 | 新建 `_chapters/NN-name.md`，用 `# 標題 {#anchor}` 開頭即可進入目錄；另外三種語言需在各自目錄放同名檔案。 |
| 本機預覽 | 執行 `./build.sh`，然後開啟 `public/index.html`。 |
