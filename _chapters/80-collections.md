# 集合 {#collections}

`Array`、`FixedArray`、`ArrayView` 是三种数组形态；`Map` 与 `Set` 是哈希容器；`Iter` 是惰性迭代器。

## Array {#array}

| 示例 | 说明 |
|---|---|
| `[1, 2, 3]` | 数组字面量；空数组写作 `[]`（需要类型标注或上下文）。 |
| `a.length()` | 元素个数。 |
| `a[i]` / `a[i] = v` | 索引读写；越界 panic。 |
| `a.get(i)` | 安全读取，返回 `T?`。 |
| `a.push(v)` | 尾部追加。 |
| `a.pop()` | 弹出尾部，返回 `T?`。 |
| `a.insert(i, v)` | 在位置 `i` 插入。 |
| `a.remove(i)` | 删除并返回位置 `i` 的元素。 |
| `a.contains(v)` | 是否包含（需要 `Eq`）。 |
| `a.search(v)` | 返回下标 `Int?`。 |
| `a.sort()` | 原地升序排序（需要 `Compare`）。 |
| `a.sort_by(fn(x, y) { y - x })` | 自定义比较器，示例为降序。 |
| `a.rev()` | 返回反转后的**新**数组。 |
| `a.rev_in_place()` | 原地反转，返回 `Unit`。 |
| `a.map(fn(x) { x * 2 })` | 映射为新数组。 |
| `a.filter(fn(x) { x > 0 })` | 过滤为新数组。 |
| `a.fold(init=0, fn(acc, x) { acc + x })` | 折叠为单值。 |
| `a.each(fn(x) { ... })` | 遍历并执行副作用。 |
| `a[1:3]` | 切片，得到 `ArrayView[T]`。 |
| `a[:]` | 整体视图，零拷贝。 |
| `a.is_empty()` | 是否为空。 |
| `names.join(",")` | `Array[String]` 拼接。 |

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

> **语义** — 数组是**引用**：传入函数后原地修改会影响调用方。需要副本时用 `a.copy()` 或 `a[:].to_owned()`。

## FixedArray 与视图 {#fixed-array}

| 示例 | 说明 |
|---|---|
| `FixedArray::make(3, 0)` | 创建长度 3、初值全为 0 的定长数组。 |
| `FixedArray::from_array([1, 2])` | 从 `Array` 复制构造。 |
| `f[i]` / `f[i] = v` | 定长数组同样支持索引读写。 |
| `f.length()` | 长度，创建后不变。 |
| `f[:]` | 转为 `ArrayView[T]`。 |
| `v.to_owned()` | 视图转回独立 `Array`。 |
| `a[1:3]` | 数组切片产生视图，不复制。 |

```moonbit
test "fixed array" {
  let f : FixedArray[Int] = FixedArray::make(3, 0)
  f[0] = 7
  inspect(f[0], content="7")
  debug_inspect(f[:].to_owned(), content="[7, 0, 0]")
}
```

## Map {#map}

| 示例 | 说明 |
|---|---|
| `{ "a": 1, "b": 2 }` | Map 字面量，类型 `Map[String, Int]`。 |
| `Map([])` | 空 Map；`Map::new()` 已弃用。 |
| `Map::from_iter([\|("a", 1)\|])` | 从键值对迭代器构造（`Iter` 字面量用 `[\| .. \|]`）。 |
| `m["a"] = 1` | 插入或覆盖。 |
| `m["a"]` | 读取；键不存在时 panic。 |
| `m.get("a")` | 安全读取，返回 `V?`。 |
| `m.get_or_default("a", 0)` | 缺失时返回默认值。 |
| `m.get_or_init("a", fn() { 0 })` | 缺失时调用函数生成并插入。 |
| `m.contains("a")` | 键是否存在。 |
| `m.remove("a")` | 删除键。 |
| `m.remove_and_get("a")` | 删除并返回旧值。 |
| `m.length()` | 键值对数量。 |
| `m.keys()` / `m.values()` | 键 / 值的迭代器。 |
| `m.to_array()` | 转为 `Array[(K, V)]`。 |
| `for k, v in m { ... }` | 遍历；**顺序未定义**，需要稳定顺序就先取出键排序。 |
| `m.map(fn(k, v) { v + 1 })` | 对值映射，返回新 Map。 |
| `m.filter(fn(k, v) { v > 0 })` | 过滤，返回新 Map。 |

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

| 示例 | 说明 |
|---|---|
| `@hashset.HashSet([])` | 创建空集合；需要导入 `moonbitlang/core/hashset`。 |
| `s.insert(v)` | 插入元素（重复插入无效果）。 |
| `s.contains(v)` | 是否包含。 |
| `s.remove(v)` | 删除元素。 |
| `s.length()` | 元素个数。 |
| `@hashset.HashSet::from_iter(xs.iter())` | 从迭代器构造。 |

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

| 示例 | 说明 |
|---|---|
| `xs.iter()` | 从数组 / Map / 字符串取得迭代器。 |
| `.map(f)` / `.filter(p)` | 惰性变换，返回新的 `Iter`。 |
| `.take(n)` / `.drop(n)` | 取前 n 个 / 跳过前 n 个。 |
| `.concat(other)` | 拼接两个迭代器。 |
| `.fold(init=, f)` | 消费迭代器并折叠。 |
| `.each(f)` | 消费迭代器并执行副作用。 |
| `.collect()` | 收集为 `Array`。 |
| `.count()` | 元素个数（消费迭代器）。 |

> **注意** {{bad}} — `Iter` 是**一次性**的：`let it = xs.iter(); it.take(2).collect(); it.drop(2).collect()` 第二次会得到空结果。需要多次遍历时先 `collect()`，或每次重新 `iter()`。
