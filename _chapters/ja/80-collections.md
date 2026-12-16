# コレクション {#collections}

`Array`、`FixedArray`、`ArrayView` は 3 種類の配列形態です。`Map` と `Set` はハッシュコンテナ、`Iter` は遅延イテレータです。

## Array {#array}

| 例 | 説明 |
|---|---|
| `[1, 2, 3]` | 配列リテラル。空配列は `[]` と書く（型注釈か文脈が必要）。 |
| `a.length()` | 要素数。 |
| `a[i]` / `a[i] = v` | インデックスの読み書き。範囲外は panic。 |
| `a.get(i)` | 安全な読み取り。`T?` を返す。 |
| `a.push(v)` | 末尾に追加。 |
| `a.pop()` | 末尾から取り出す。`T?` を返す。 |
| `a.insert(i, v)` | 位置 `i` に挿入。 |
| `a.remove(i)` | 位置 `i` の要素を削除して返す。 |
| `a.contains(v)` | 含むか（`Eq` が必要）。 |
| `a.search(v)` | 添字 `Int?` を返す。 |
| `a.sort()` | その場で昇順ソート（`Compare` が必要）。 |
| `a.sort_by(fn(x, y) { y - x })` | カスタム比較関数。例は降順。 |
| `a.rev()` | 反転した**新しい**配列を返す。 |
| `a.rev_in_place()` | その場で反転。`Unit` を返す。 |
| `a.map(fn(x) { x * 2 })` | 新しい配列へマップ。 |
| `a.filter(fn(x) { x > 0 })` | 新しい配列へフィルタ。 |
| `a.fold(init=0, fn(acc, x) { acc + x })` | 単一の値へ畳み込む。 |
| `a.each(fn(x) { ... })` | 走査して副作用を実行。 |
| `a[1:3]` | スライス。`ArrayView[T]` を返す。 |
| `a[:]` | 全体のビュー。ゼロコピー。 |
| `a.is_empty()` | 空かどうか。 |
| `names.join(",")` | `Array[String]` の連結。 |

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

> **セマンティクス** — 配列は**参照**です。関数に渡したあとでその場で変更すると、呼び出し側にも影響します。コピーが必要なときは `a.copy()` か `a[:].to_owned()` を使ってください。

## FixedArray とビュー {#fixed-array}

| 例 | 説明 |
|---|---|
| `FixedArray::make(3, 0)` | 長さ 3、初期値がすべて 0 の固定長配列を作成。 |
| `FixedArray::from_array([1, 2])` | `Array` からコピーして構築。 |
| `f[i]` / `f[i] = v` | 固定長配列もインデックスの読み書きをサポート。 |
| `f.length()` | 長さ。作成後は不変。 |
| `f[:]` | `ArrayView[T]` に変換。 |
| `v.to_owned()` | ビューを独立した `Array` に戻す。 |
| `a[1:3]` | 配列のスライスはビューを生成し、コピーしない。 |

```moonbit
test "fixed array" {
  let f : FixedArray[Int] = FixedArray::make(3, 0)
  f[0] = 7
  inspect(f[0], content="7")
  debug_inspect(f[:].to_owned(), content="[7, 0, 0]")
}
```

## Map {#map}

| 例 | 説明 |
|---|---|
| `{ "a": 1, "b": 2 }` | Map リテラル。型は `Map[String, Int]`。 |
| `Map([])` | 空の Map。`Map::new()` は非推奨。 |
| `Map::from_iter([\|("a", 1)\|])` | キーと値のペアのイテレータから構築（`Iter` リテラルは `[\| .. \|]` を使う）。 |
| `m["a"] = 1` | 挿入または上書き。 |
| `m["a"]` | 読み取り。キーが存在しないときは panic。 |
| `m.get("a")` | 安全な読み取り。`V?` を返す。 |
| `m.get_or_default("a", 0)` | 欠けているときデフォルト値を返す。 |
| `m.get_or_init("a", fn() { 0 })` | 欠けているときに関数を呼び出して生成し、挿入する。 |
| `m.contains("a")` | キーが存在するか。 |
| `m.remove("a")` | キーを削除。 |
| `m.remove_and_get("a")` | 削除して古い値を返す。 |
| `m.length()` | キーと値のペアの数。 |
| `m.keys()` / `m.values()` | キー / 値のイテレータ。 |
| `m.to_array()` | `Array[(K, V)]` に変換。 |
| `for k, v in m { ... }` | 走査。**順序は未定義**なので、安定した順序が必要なら先にキーを取り出してソートする。 |
| `m.map(fn(k, v) { v + 1 })` | 値にマップ。新しい Map を返す。 |
| `m.filter(fn(k, v) { v > 0 })` | フィルタ。新しい Map を返す。 |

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

| 例 | 説明 |
|---|---|
| `@hashset.HashSet([])` | 空の集合を作成。`moonbitlang/core/hashset` のインポートが必要。 |
| `s.insert(v)` | 要素を挿入（重複挿入は効果なし）。 |
| `s.contains(v)` | 含むか。 |
| `s.remove(v)` | 要素を削除。 |
| `s.length()` | 要素数。 |
| `@hashset.HashSet::from_iter(xs.iter())` | イテレータから構築。 |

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

| 例 | 説明 |
|---|---|
| `xs.iter()` | 配列 / Map / 文字列からイテレータを取得。 |
| `.map(f)` / `.filter(p)` | 遅延変換。新しい `Iter` を返す。 |
| `.take(n)` / `.drop(n)` | 先頭 n 個を取る / 先頭 n 個を飛ばす。 |
| `.concat(other)` | 2 つのイテレータを連結。 |
| `.fold(init=, f)` | イテレータを消費して畳み込む。 |
| `.each(f)` | イテレータを消費して副作用を実行。 |
| `.collect()` | `Array` に収集。 |
| `.count()` | 要素数（イテレータを消費）。 |

> **注意** {{bad}} — `Iter` は**1 回限り**です。`let it = xs.iter(); it.take(2).collect(); it.drop(2).collect()` の 2 回目は空の結果になります。複数回走査するなら先に `collect()` するか、毎回 `iter()` し直してください。
