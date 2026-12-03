# 你好，MoonBit {#hello}

MoonBit 是面向雲與邊緣運算的端到端語言工具鏈，可編譯到 **Wasm**、**Wasm GC**、**JavaScript** 與 **Native** 四種後端。它把代數資料型別、模式匹配、trait、檢查式錯誤處理與 async 放進一套小巧的語法裡，並自帶建置系統、套件管理器、測試與文件工具。

本頁是一份**單頁速查表**：依主題羅列語法與標準函式庫用法，適合已經會寫程式、需要快速查找的人。語法以 `moonc 1.0.0-rc1` 為準，關鍵範例經本機編譯驗證。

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
moon new hello      # 建立模組
cd hello
moon run cmd/main   # 執行
moon test           # 跑測試
```

線上試用：{{T}} · 下載與 IDE 設定：{{M /download/}}

## 語言特性 {#features}

- **運算式導向**：`if`、`match`、迴圈都會回傳值；函式主體最後一個運算式即回傳值。
- **預設參照語意**：陣列、Map、含 `mut` 欄位的結構體以參照傳遞；原始型別用 `Ref[T]` 明確可變。
- **無生命週期標註**：有 GC，沒有所有權系統，學習曲線比 Rust 平緩。
- **檢查式錯誤**：函式用 `raise E` 宣告可能拋出的錯誤，編譯器強制呼叫端處理或繼續傳播。
- **多後端**：同一模組可混合 native 與 wasm/js 套件，共用領域模型。
- **編譯快、體積小**：官方基準強調編譯速度與 Wasm 產物體積。

## 圖例 {#legend}

| 符號 | 含義 |
|---|---|
| {{L language/index.html}} | 連結到**語言參考**（docs.moonbitlang.com） |
| {{T}} | 連結到**線上演練場**（tour.moonbitlang.com） |
| {{A builtin/}} | 連結到**標準函式庫 API**（mooncakes.io） |
| {{P moonbitlang/x}} | 連結到 **mooncakes 套件**頁面 |
| {{G index.html}} | 連結到**教學** |
| {{D index.html}} | 連結到**工具鏈文件** |
| {{M}} | 連結到 **MoonBit 官網** |
| {{bad}} | **錯誤範例**或常見陷阱 |
| {{dep}} | 已**棄用**，新程式碼不要使用 |
| {{exp}} | **實驗性**特性，可能變動 |
| {{hot}} | **推薦**用法 |
| {{note 1}} | 註腳 |

## 本頁約定 {#conventions}

- 程式碼區塊中的 `...` 表示省略的實作細節。
- `T?` 是 `Option[T]` 的簡寫，`T` 可以是任意型別。
- 標註 {{exp}} 的內容在不同版本間可能調整；升級工具鏈後請以 `moon check` 為準。
- 型別名稱預設 `UpperCamel`，值與函式預設 `lower_snake`，列舉建構子必須大寫開頭。
