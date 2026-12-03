# ジェネリクスと trait {#generics}

MoonBit の抽象化機構は 2 つだけです。**ジェネリクス**（コンパイル時の単態化）と **trait**（振る舞いの制約）。継承も仮想表の構文もありません。

## ジェネリクス {#generic}

| 例 | 説明 |
|---|---|
| `fn[T] id(x : T) -> T { x }` | 型パラメータは `fn` の後ろに書く。 |
| `fn[A, B] pair(a : A, b : B) -> (A, B) { (a, b) }` | 複数の型パラメータ。 |
| `fn[T : Show] f(x : T) -> String { x.to_string() }` | trait で型パラメータを制約する。`+` で複数の制約をつなぐ。 |
| `struct Box[T] { value : T }` | ジェネリック構造体。 |
| `enum Tree[T] { Leaf(T); Node(Tree[T], Tree[T]) }` | ジェネリックな再帰 enum。 |
| `pub impl[T] Size for Box[T] with size(self) { ... }` | ジェネリックな trait 実装。`impl` の後ろの `[T]` が型パラメータを宣言する。 |
| `#derive(Debug)` | 派生した実装は、フィールドにも同じ制約を自動で付ける。 |

## trait を定義する {#traits}

| 例 | 説明 |
|---|---|
| `trait T { method(Self) -> Int }` | trait を定義。メソッドシグネチャには**`fn` を書かない**。`Self` は実装する型を指す。 |
| `pub trait T { ... }` | trait を公開。デフォルトでは現在のパッケージ内でのみ実装できる。 |
| `pub(open) trait T { ... }` | **パッケージ外**の型がこの trait を実装できるようにする。 |
| `trait T { f(Self) -> Int; g(Self) -> String }` | 1 つの trait に複数のメソッドを宣言できる。 |
| `impl T for S with f(self) { ... }` | **1 つ**のメソッドを実装。複数のメソッドには複数の `impl` ブロックを書く。 |
| `pub impl T for S with f(self) { ... }` | 実装を公開。パッケージ外のジェネリックコードで使えるようにする。 |
| `pub extend S with T::{f}` | trait メソッドを `s.f()` のメソッド呼び出し構文に昇格する。 |
| `T::f(value)` | 明示的な限定呼び出し。ジェネリックな文脈でよく使う。 |

```moonbit
pub trait Shape {
  area(Self) -> Double
  name(Self) -> String
}

pub(all) struct Circle {
  r : Double
}

pub impl Shape for Circle with area(self) {
  3.14159 * self.r * self.r
}

pub impl Shape for Circle with name(self) {
  "circle"
}

pub fn[T : Shape] describe(s : T) -> String {
  "\{T::name(s)}: \{T::area(s)}"
}

test "trait" {
  inspect(describe(Circle::{ r: 1.0 }).has_prefix("circle"), content="true")
}
```

## 演算子オーバーロード {#operators}

| 構文 | trait とメソッド | 例 |
|---|---|---|
| `a + b` | `Add::add` | `Vec(1, 2) + Vec(3, 4)` |
| `a - b` | `Sub::sub` | `a - b` |
| `a * b` | `Mul::mul` | `a * 2` |
| `a / b` | `Div::div` | `a / 2` |
| `a % b` | `Mod::mod` | `a % 2` |
| `-a` | `Neg::neg` | `-a` |
| `a == b` / `a != b` | `Eq::equal` / `not_equal` | `p == q` |
| `a < b` など | `Compare::compare` | `p < q` |
| `a & b` / `a \| b` / `a ^ b` | `BitAnd::land` / `BitOr::lor` / `BitXOr::lxor` | ビット演算 |
| `a << n` / `a >> n` | `Shl::shl` / `Shr::shr` | シフト |
| `a[i]` | `at` | インデックスの読み取り |
| `a[i] = v` | `set` | インデックスの書き込み |

```moonbit
pub(all) struct Vec2(Int, Int)

pub impl Add for Vec2 with add(self, other) {
  Vec2(self.0 + other.0, self.1 + other.1)
}

test "operator" {
  let v = Vec2(1, 2) + Vec2(3, 4)
  inspect(v.0, content="4")
}
```

## 派生 {#derive}

| 派生 | 生成される内容 |
|---|---|
| `#derive(Debug)` | 構造化されたデバッグ出力。`@debug.to_string` と `debug_inspect` を組み合わせる。 |
| `#derive(Eq)` | `==` / `!=`。フィールドごとに比較する。 |
| `#derive(Compare)` | `<`、`<=`、`>`、`>=`。enum は宣言順で比較される。 |
| `#derive(Hash)` | `Map` / `Set` のキーに使える。 |
| `#derive(Default)` | `Default::default()`。enum は引数なしコンストラクタをちょうど 1 つ持つ必要がある。 |
| `#derive(ToJson)` | JSON へシリアライズ。`@json.to_json` と組み合わせる。 |
| `#derive(FromJson)` | JSON からデシリアライズ。`@json.from_json` と組み合わせる。 |
| `#derive(Arbitrary)` | ランダム値を生成。プロパティテストに使う。 |

```moonbit
#derive(Debug, Eq, Compare, Hash, Default)
pub(all) struct Config {
  host : String
  port : Int
}

/// 派生は実装を生成するだけ。メソッドとして使うには明示的に昇格する必要がある。
pub extend Config with Debug::{to_repr}

test "derive" {
  let c : Config = Default::default()
  inspect(c.port, content="0")
  inspect(@debug.to_string(c), content="{ host: \"\", port: 0 }")
}
```

> **注意** {{bad}} — `derive(...)` を型の後ろに書く旧構文は非推奨です {{dep}}。`#derive(...)` は宣言の**前**に置いてください。`#derive(Show)` も同様に非推奨で、デバッグには `Debug` を使ってください。

> **注意** {{bad}} — 派生した trait メソッドは**自動では**メソッド呼び出しに現れません。パッケージ外で `value.method()` を使うには `pub extend Type with Trait::{method}` が必要です。
