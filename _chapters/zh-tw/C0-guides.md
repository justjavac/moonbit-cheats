# 編碼指南 {#guides}

這一節是**觀點**而非規範：讓程式碼更短、更清晰、更快的一些習慣。

## 慣用法 {#idiomatic}

| 習慣 | 原因 |
|---|---|
| 用運算式代替 `return` | `if`/`match`/迴圈本身有值，函式主體最後一行就是回傳值。 |
| 用 `Option[T]` 代替哨兵值 | `-1`、`""`、`null` 都不如 `None` 明確。 |
| 用 `match` 窮盡分支 | 編譯器強制涵蓋所有建構子，新增分支時不會漏。 |
| 用 `guard ... else` 提前離開 | 把異常路徑放前面，主流程保持平鋪。 |
| 錯誤型別用 `suberror` 列舉 | 呼叫端可以依建構子分支，而不是匹配錯誤字串。 |
| 解析時用 `StringView` | `s[a:b]`、`split` 都不複製，適合處理大輸入。 |
| 公開結構體預設 `pub`，需要外部建構才 `pub(all)` | 縮小 API 面，避免外部繞過不變量。 |
| 給型別加 `#derive(Debug, Eq)` | 除錯輸出與比較幾乎總是需要。 |
| 參數多時用標籤參數 | 呼叫點可讀：`create_window(title="x", width=800)`。 |
| 一個目錄一個內聚的套件 | 套件是可見性邊界，也是編譯與快取的單位。 |

```moonbit
// 推薦：運算式 + guard + match
fn classify(x : Int) -> String {
  guard x >= 0 else { return "negative" }
  match x {
    0 => "zero"
    1..=9 => "digit"
    _ => "large"
  }
}
```

## 效能 {#performance}

| 建議 | 說明 |
|---|---|
| 迴圈串接用 `StringBuilder` | `s = s + piece` 每次都配置新字串。 |
| 大陣列走訪用 `ArrayView` | `a[:]` 與 `a[1:3]` 不複製底層資料。 |
| 長度固定的緩衝區用 `FixedArray` | 避免動態擴充與額外的容量欄位。 |
| 需要頻繁依索引存取時用 `Array` | `Map` 有雜湊開銷，適合稀疏鍵。 |
| 避免不必要的 `to_string` | 字串配置是常見熱點；日誌等級關閉時不要建構訊息。 |
| 熱路徑用具體型別而非泛型 | 泛型會單態化，通常沒問題；但過度泛化會增加編譯產物。 |
| 發布建置加 `--release` | 關閉除錯檢查並取得最佳化。 |
| 用 `moon bench` 量化 | 不要憑直覺最佳化；先測量再改。 |

> **提醒** —— MoonBit 的陣列、Map 是參照語意，函式簽章不會複製資料；真正需要副本時才呼叫 `copy()`，不要習慣性地防禦性複製。

## 常見陷阱 {#pitfalls}

| 陷阱 | 正確做法 |
|---|---|
| 用 `s.length()` 數「字元」 | 用 `s.char_length()`；`length()` 是 UTF-16 code unit。 |
| 重複消費同一個 `Iter` | 迭代器是一次性的；多次走訪請先 `collect()`。 |
| 以為陣列傳參是複製 | 陣列是參照，函式內修改會影響呼叫端。 |
| 在頂層寫 `let mut` | 頂層綁定不可變；用 `Ref` 或結構體欄位。 |
| `let Some(x) = opt` | 可失敗解構用 `match` / `guard ... else` / `if ... is`。 |
| `42.to_string()` | 整數字面量呼叫方法要加括號：`(42).to_string()`。 |
| 結構體字面量型別歧義 | 加型別標註或寫 `Type::{ ... }`。 |
| 在 `for` 外使用 `0..<n` | 區間可直接用於 `for .. in` 和清單推導；其他位置需先收集成陣列。 |
| 忘記 `mut` 欄位 | 欄位預設不可變，修改前先在宣告處加 `mut`。 |
| 整數除法當浮點用 | `7 / 2 == 3`；需要小數先轉 `Double`。 |

## 從舊版本遷移 {#migration}

| 舊寫法 {{dep}} | 新寫法 |
|---|---|
| `try? expr` | `try Ok(expr) catch { e => Err(e) }` |
| `derive(Show, Eq)` | `#derive(Debug, Eq)`（放在宣告前） |
| `fn f[T](x : T)` | `fn[T] f(x : T)` |
| `Map::new()` | `Map([])` |
| `Iter` 字面量 `[("a", 1)]` | `[\|("a", 1)\|]` |
| `Set::new()` | `@hashset.HashSet([])` |
| `StringBuilder::new()` | `StringBuilder()` |
| `s.starts_with(x)` | `s.has_prefix(x)` |
| `s.ends_with(x)` | `s.has_suffix(x)` |
| `s.substring(start=, end=)` | `s[a:b]` |
| `m.size()` | `m.length()` |
| `opt.is_some()` | `opt is Some(_)` |
| `loop { ... }` | `for state = init { ... }` 或 `while true { ... }` |
| 視圖上的 `.to_string()` | `.to_owned()` |

> **建議** —— 升級工具鏈後先跑 `moon fmt` 統一格式，再跑 `moon fix`（實驗性）自動套用可遷移的棄用修復，然後 `moon check`，依剩餘棄用警告逐條替換；`moon explain --diagnostic <編號或名稱>` 可以查看每條診斷的官方說明。
