# 集合 {#collections}

`Array`、`FixedArray`、`ArrayView` 是三種陣列形態；`Map` 與 `Set` 是雜湊容器；`Iter` 是惰性迭代器。

## Array {#array}

| 範例 | 說明 |
|---|---|
| `[1, 2, 3]` | 陣列字面量；空陣列寫作 `[]`（需要型別標註或上下文）。 |
| `a.length()` | 元素個數。 |
| `a[i]` / `a[i] = v` | 索引讀寫；越界 panic。 |
| `a.get(i)` | 安全讀取，回傳 `T?`。 |
| `a.push(v)` | 尾部追加。 |
| `a.pop()` | 彈出尾部，回傳 `T?`。 |
| `a.insert(i, v)` | 在位置 `i` 插入。 |
| `a.remove(i)` | 刪除並回傳位置 `i` 的元素。 |
| `a.contains(v)` | 是否包含（需要 `Eq`）。 |
| `a.search(v)` | 回傳索引 `Int?`。 |
| `a.sort()` | 原地遞增排序（需要 `Compare`）。 |
| `a.sort_by(fn(x, y) { y - x })` | 自訂比較器，範例為遞減。 |
| `a.rev()` | 回傳反轉後的**新**陣列。 |
| `a.rev_in_place()` | 原地反轉，回傳 `Unit`。 |
| `a.map(fn(x) { x * 2 })` | 映射為新陣列。 |
| `a.filter(fn(x) { x > 0 })` | 過濾為新陣列。 |
| `a.fold(init=0, fn(acc, x) { acc + x })` | 摺疊為單值。 |
| `a.each(fn(x) { ... })` | 走訪並執行副作用。 |
| `a[1:3]` | 切片，得到 `ArrayView[T]`。 |
| `a[:]` | 整體視圖，零複製。 |
| `a.is_empty()` | 是否為空。 |
| `names.join(",")` | `Array[String]` 串接。 |

```moonbit
test "array" {
  let a = [3, 1, 2]
  a.push(4)
  a.sort()
  debug_inspect(a, content="[1, 2, 3, 4]")
  debug_inspect(a.map(x => x * 2), content="[2, 4, 6, 8]")
  debug_inspect(a.filter(x => x > 2), content="[3, 4]")
  inspect(a.fold(init=0, fn(acc, x) { acc + x }), content="10")
  debug_inspect(a[1:3].to_owned(), content="[2, 3]")
}
```

> **語意** —— 陣列是**參照**：傳入函式後原地修改會影響呼叫端。需要副本時用 `a.copy()` 或 `a[:].to_owned()`。

## FixedArray 與視圖 {#fixed-array}

| 範例 | 說明 |
|---|---|
| `FixedArray::make(3, 0)` | 建立長度 3、初值全為 0 的定長陣列。 |
| `FixedArray::from_array([1, 2])` | 從 `Array` 複製建構。 |
| `f[i]` / `f[i] = v` | 定長陣列同樣支援索引讀寫。 |
| `f.length()` | 長度，建立後不變。 |
| `f[:]` | 轉為 `ArrayView[T]`。 |
| `v.to_owned()` | 視圖轉回獨立 `Array`。 |
| `a[1:3]` | 陣列切片產生視圖，不複製。 |

```moonbit
test "fixed array" {
  let f : FixedArray[Int] = FixedArray::make(3, 0)
  f[0] = 7
  inspect(f[0], content="7")
  debug_inspect(f[:].to_owned(), content="[7, 0, 0]")
}
```

## Map {#map}

| 範例 | 說明 |
|---|---|
| `{ "a": 1, "b": 2 }` | Map 字面量，型別 `Map[String, Int]`。 |
| `Map([])` | 空 Map；`Map::new()` 已棄用。 |
| `Map::from_iter([\|("a", 1)\|])` | 從鍵值對迭代器建構（`Iter` 字面量用 `[\| .. \|]`）。 |
| `m["a"] = 1` | 插入或覆蓋。 |
| `m["a"]` | 讀取；鍵不存在時 panic。 |
| `m.get("a")` | 安全讀取，回傳 `V?`。 |
| `m.get_or_default("a", 0)` | 缺失時回傳預設值。 |
| `m.get_or_init("a", fn() { 0 })` | 缺失時呼叫函式產生並插入。 |
| `m.contains("a")` | 鍵是否存在。 |
| `m.remove("a")` | 刪除鍵。 |
| `m.remove_and_get("a")` | 刪除並回傳舊值。 |
| `m.length()` | 鍵值對數量。 |
| `m.keys()` / `m.values()` | 鍵 / 值的迭代器。 |
| `m.to_array()` | 轉為 `Array[(K, V)]`。 |
| `for k, v in m { ... }` | 走訪；**順序未定義**，需要穩定順序就先取出鍵排序。 |
| `m.map(fn(k, v) { v + 1 })` | 對值映射，回傳新 Map。 |
| `m.filter(fn(k, v) { v > 0 })` | 過濾，回傳新 Map。 |

```moonbit
test "map" {
  let m : Map[String, Int] = { "a": 1, "b": 2 }
  m["c"] = 3
  debug_inspect(m.get("a"), content="Some(1)")
  inspect(m.get_or_default("z", 0), content="0")
  inspect(m.length(), content="3")
  let mut total = 0
  for _k, v in m {
    total = total + v
  }
  inspect(total, content="6")
}
```

## Set {#set}

| 範例 | 說明 |
|---|---|
| `@hashset.HashSet([])` | 建立空集合；需要匯入 `moonbitlang/core/hashset`。 |
| `s.insert(v)` | 插入元素（重複插入無效果）。 |
| `s.contains(v)` | 是否包含。 |
| `s.remove(v)` | 刪除元素。 |
| `s.length()` | 元素個數。 |
| `@hashset.HashSet::from_iter(xs.iter())` | 從迭代器建構。 |

```moonbit
test "set" {
  let s : @hashset.HashSet[Int] = @hashset.HashSet([])
  s.insert(1)
  s.insert(1)
  inspect(s.length(), content="1")
  inspect(s.contains(1), content="true")
}
```

## Iter {#iter}

| 範例 | 說明 |
|---|---|
| `xs.iter()` | 從陣列 / Map / 字串取得迭代器。 |
| `.map(f)` / `.filter(p)` | 惰性變換，回傳新的 `Iter`。 |
| `.take(n)` / `.drop(n)` | 取前 n 個 / 跳過前 n 個。 |
| `.concat(other)` | 串接兩個迭代器。 |
| `.fold(init=, f)` | 消費迭代器並摺疊。 |
| `.each(f)` | 消費迭代器並執行副作用。 |
| `.collect()` | 收集為 `Array`。 |
| `.count()` | 元素個數（消費迭代器）。 |

> **注意** {{bad}} —— `Iter` 是**一次性**的：`let it = xs.iter(); it.take(2).collect(); it.drop(2).collect()` 第二次會得到空結果。需要多次走訪時先 `collect()`，或每次重新 `iter()`。
