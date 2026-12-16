# Collections {#collections}

`Array`, `FixedArray`, and `ArrayView` are three array forms; `Map` and `Set` are hash containers; `Iter` is a lazy iterator.

## Array {#array}

| Example | Description |
|---|---|
| `[1, 2, 3]` | Array literal; an empty array is written `[]` (needs a type annotation or context). |
| `a.length()` | Number of elements. |
| `a[i]` / `a[i] = v` | Index read and write; panics out of bounds. |
| `a.get(i)` | Safe read, returns `T?`. |
| `a.push(v)` | Append to the end. |
| `a.pop()` | Pop from the end, returns `T?`. |
| `a.insert(i, v)` | Insert at position `i`. |
| `a.remove(i)` | Remove and return the element at position `i`. |
| `a.contains(v)` | Whether it contains `v` (requires `Eq`). |
| `a.search(v)` | Return the index as `Int?`. |
| `a.sort()` | Sort in place ascending (requires `Compare`). |
| `a.sort_by(fn(x, y) { y - x })` | Custom comparator; the example sorts descending. |
| `a.rev()` | Return a reversed **new** array. |
| `a.rev_in_place()` | Reverse in place, returns `Unit`. |
| `a.map(fn(x) { x * 2 })` | Map to a new array. |
| `a.filter(fn(x) { x > 0 })` | Filter into a new array. |
| `a.fold(init=0, fn(acc, x) { acc + x })` | Fold to a single value. |
| `a.each(fn(x) { ... })` | Iterate and run side effects. |
| `a[1:3]` | Slice to an `ArrayView[T]`. |
| `a[:]` | Full view, zero-copy. |
| `a.is_empty()` | Whether it is empty. |
| `names.join(",")` | Join `Array[String]`. |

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

> **Semantics** — Arrays are **references**: in-place modification after passing to a function affects the caller. When you need a copy, use `a.copy()` or `a[:].to_owned()`.

## FixedArray and views {#fixed-array}

| Example | Description |
|---|---|
| `FixedArray::make(3, 0)` | Create a fixed-length array of length 3, all initialized to 0. |
| `FixedArray::from_array([1, 2])` | Copy-construct from an `Array`. |
| `f[i]` / `f[i] = v` | Fixed-length arrays also support index read and write. |
| `f.length()` | Length; unchanged after creation. |
| `f[:]` | Convert to `ArrayView[T]`. |
| `v.to_owned()` | Convert a view back to an owned `Array`. |
| `a[1:3]` | Array slicing produces a view without copying. |

```moonbit
test "fixed array" {
  let f : FixedArray[Int] = FixedArray::make(3, 0)
  f[0] = 7
  inspect(f[0], content="7")
  debug_inspect(f[:].to_owned(), content="[7, 0, 0]")
}
```

## Map {#map}

| Example | Description |
|---|---|
| `{ "a": 1, "b": 2 }` | Map literal, type `Map[String, Int]`. |
| `Map([])` | Empty Map; `Map::new()` is deprecated. |
| `Map::from_iter([\|("a", 1)\|])` | Construct from a key-value iterator (use `[\| .. \|]` for `Iter` literals). |
| `m["a"] = 1` | Insert or overwrite. |
| `m["a"]` | Read; panics when the key is absent. |
| `m.get("a")` | Safe read, returns `V?`. |
| `m.get_or_default("a", 0)` | Return a default when missing. |
| `m.get_or_init("a", fn() { 0 })` | Call a function to generate and insert when missing. |
| `m.contains("a")` | Whether the key exists. |
| `m.remove("a")` | Remove the key. |
| `m.remove_and_get("a")` | Remove and return the old value. |
| `m.length()` | Number of key-value pairs. |
| `m.keys()` / `m.values()` | Iterator over keys / values. |
| `m.to_array()` | Convert to `Array[(K, V)]`. |
| `for k, v in m { ... }` | Iterate; **order is undefined**, so if you need stable order, extract the keys and sort first. |
| `m.map(fn(k, v) { v + 1 })` | Map over values, returns a new Map. |
| `m.filter(fn(k, v) { v > 0 })` | Filter, returns a new Map. |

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

| Example | Description |
|---|---|
| `@hashset.HashSet([])` | Create an empty set; requires importing `moonbitlang/core/hashset`. |
| `s.insert(v)` | Insert an element (duplicate inserts have no effect). |
| `s.contains(v)` | Whether it contains `v`. |
| `s.remove(v)` | Remove an element. |
| `s.length()` | Number of elements. |
| `@hashset.HashSet::from_iter(xs.iter())` | Construct from an iterator. |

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

| Example | Description |
|---|---|
| `xs.iter()` | Get an iterator from an array / Map / string. |
| `.map(f)` / `.filter(p)` | Lazy transform, returns a new `Iter`. |
| `.take(n)` / `.drop(n)` | Take the first n / skip the first n. |
| `.concat(other)` | Concatenate two iterators. |
| `.fold(init=, f)` | Consume the iterator and fold. |
| `.each(f)` | Consume the iterator and run side effects. |
| `.collect()` | Collect into an `Array`. |
| `.count()` | Number of elements (consumes the iterator). |

> **Note** {{bad}} — `Iter` is **single-use**: after `let it = xs.iter(); it.take(2).collect(); it.drop(2).collect()`, the second call yields an empty result. For multiple traversals, `collect()` first or call `iter()` again each time.
