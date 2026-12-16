# 関数と振る舞い {#functions}

関数は MoonBit の基本的な構成単位です。トップレベル関数、メソッド、クロージャは同じ `fn` 構文を共有します。

## 関数を定義する {#fn-defs}

| 例 | 説明 |
|---|---|
| `fn f(x : Int) -> Int { x + 1 }` | 通常の関数。最後の式が戻り値。 |
| `fn f() -> Unit { }` | 戻り値なし。`-> Unit` は省略できる。 |
| `fn main { }` | プログラムのエントリポイント。引数も戻り値もない。 |
| `pub fn f() -> Int { 1 }` | パッケージ外へ公開。デフォルトは `priv`。 |
| `fn[T] id(x : T) -> T { x }` | **ジェネリックパラメータは `fn` の後ろ**に書く。関数名の後ろではない。 |
| `fn[A, B] pair(a : A, b : B) -> (A, B) { (a, b) }` | 複数の型パラメータ。 |
| `fn[T : Show + Eq] f(x : T) -> Unit { }` | trait 制約付きのジェネリクス。 |
| `fn f(x~ : Int) -> Int { x }` | **必須のラベル付き引数**。呼び出し時に `x=` を必ず書く。 |
| `fn f(x? : Int = 0) -> Int { x }` | **省略可能なラベル付き引数**。デフォルト値を持つ。 |
| `fn f(x : Int, y? : Int = 1) -> Int { x + y }` | 位置引数とラベル付き引数は混在できる。ラベル付き引数は後ろに置く。 |
| `fn f() -> Int raise MyError { ... }` | `MyError` を送出する可能性を宣言。エラーは自動で上位へ伝播する。 |
| `fn f() -> Int raise { ... }` | 具体的なエラー型を気にしない場合は `raise` だけを書く。 |
| `async fn f() -> Int { ... }` | 非同期関数。呼び出し側に `await` は不要で、そのまま結果が得られる。 |
| `extern "C" fn f(x : Int) -> Int = "sym"` | 外部関数宣言。[FFI](#ffi) を参照。 |
| `fn f() -> Int { return 1 }` | `return` は早期リターンに使う。末尾の式に `return` を書く必要はない。 |

```moonbit
/// 階乗を計算する。`///` コメントはドキュメントに載り、テストにも参加する。
pub fn factorial(n : Int) -> Int {
  if n <= 1 {
    1
  } else {
    n * factorial(n - 1)
  }
}
```

> トップレベル関数は**デフォルトで相互再帰**を許し、事前宣言は不要です。ローカルの `fn` も再帰できます。

## 呼び出しとラベル付き引数 {#calls}

| 例 | 説明 |
|---|---|
| `f(1, 2)` | 位置引数での呼び出し。 |
| `f(x=1, y=2)` | ラベル付き引数は任意の順序で指定できる。 |
| `f(x~, y~)` | 省略記法。`x=x, y=y` の意味で、同名の変数をそのまま渡す。 |
| `f(1)` | デフォルト値付きの省略可能引数を省略。 |
| `p.area()` | メソッド呼び出し構文。`Shape::area(p)` と等価。 |
| `Shape::area(p)` | 明示的な限定呼び出し。同名メソッドとの混同を避ける。 |
| `xs.map(fn(x) { x * 2 })` | クロージャを値として渡す。 |
| `xs.map(double)` | 名前付き関数も第一級の値。 |
| `expr \|> f` | パイプ。左辺の結果を右辺の関数の第 1 引数として渡す。 |
| `expr \|> x => { x + 1 }` | パイプと無名関数の組み合わせ。`x => expr` はクロージャの省略記法。 |

## メソッドと trait 実装 {#methods}

| 例 | 説明 |
|---|---|
| `fn Type::method(self : Type) -> Int { ... }` | 型に**固有メソッド**を追加。`value.method()` で呼べる。 |
| `fn Type::new(x : Int) -> Type { ... }` | 関連関数（`self` なし）。`Type::new(1)` で呼ぶ。 |
| `impl Trait for Type with method(self) { ... }` | trait の**1 つ**のメソッドを実装。複数のメソッドには複数の `impl` ブロックを書く。 |
| `pub impl Trait for Type with method(self) { ... }` | trait 実装を公開。パッケージ外のジェネリックコードで使えるようにする。 |
| `pub extend Type with Trait::{method}` | trait メソッドを**昇格**し、メソッド呼び出し構文（`value.method()`）で使えるようにする。 |
| `impl Add for Vec with add(self, other) { ... }` | 演算子オーバーロード。[ジェネリクスと trait](#generics) を参照。 |

```moonbit
pub(all) struct Rect {
  width : Double
  height : Double
}

/// 固有メソッド：第 1 引数が self。
pub fn Rect::area(self : Rect) -> Double {
  self.width * self.height
}

/// 関連関数：self なし。
pub fn Rect::square(side : Double) -> Rect {
  { width: side, height: side }
}

test "methods" {
  let r = Rect::square(2.0)
  inspect(r.area(), content="4")
}
```

## クロージャ {#closures}

| 例 | 説明 |
|---|---|
| `fn(x) { x * 2 }` | 無名関数。引数の型は推論できる。 |
| `fn(x : Int) -> Int { x * 2 }` | 完全に注釈を付けた無名関数。 |
| `x => x * 2` | 単一式の省略記法。`\|>` や高階関数でよく使う。 |
| `let f = fn(x) { x + 1 }` | クロージャは値であり、束縛・引数渡し・返却ができる。 |
| `fn() { counter.val = counter.val + 1 }` | クロージャは外側の変数をキャプチャする。キャプチャした可変状態には `Ref` を使う。 |

```moonbit
test "closures" {
  let double = fn(x : Int) -> Int { x * 2 }
  debug_inspect([1, 2, 3].map(double), content="[2, 4, 6]")
  debug_inspect([1, 2, 3].map(x => x + 1), content="[2, 3, 4]")
}
```

## 特殊な関数 {#special-fns}

| 例 | 説明 |
|---|---|
| `test "name" { ... }` | テストブロック。`moon test` が収集して実行する。 |
| `test { ... }` | 無名テストブロック。名前は自動生成される。 |
| `async test "name" { ... }` | 非同期テスト。 |
| `fn main { ... }` | 実行可能パッケージのエントリポイント。`pkgtype(kind: "executable")` と組み合わせる。 |
| `test "bench ..." (b : @bench.T) { b.bench(...) }` | ベンチマーク：`moonbitlang/core/bench` をインポートし、`moon bench` で実行する（`moon test` では実行されない）。 |
| `extern "js" fn f() -> Int = "() => 1"` | JS バックエンドの FFI。関数本体は JavaScript のソースコード。 |
| `extern "C" fn f(x : Int) -> Int = "c_symbol"` | Native バックエンドの FFI。 |

> **落とし穴** {{bad}} — トップレベル関数はデフォルトで相互再帰でき、ローカルの `fn` も自分自身を再帰できますが、**ローカル関数同士は相互再帰できません**。「未バインドの識別子」が出たら、どちらかをトップレベル関数に移動してください。
