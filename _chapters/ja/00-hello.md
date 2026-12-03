# こんにちは、MoonBit {#hello}

MoonBit はクラウドとエッジコンピューティング向けのエンドツーエンド言語ツールチェーンで、**Wasm**、**Wasm GC**、**JavaScript**、**Native** の 4 つのバックエンドにコンパイルできます。代数データ型、パターンマッチ、trait、チェック付きエラー処理、async を小さな構文にまとめ、ビルドシステム、パッケージマネージャ、テスト、ドキュメントツールを標準で備えています。

本ページは**1 ページのチートシート**です。トピック別に構文と標準ライブラリの使い方を並べ、すでにプログラミングを理解していて素早く引ける人に向けています。構文は `moonc 1.0.0-rc1` に準拠し、主要な例はローカルでのコンパイルで検証済みです。

## 30 秒で始める {#quickstart}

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
moon new hello      # モジュールを作成
cd hello
moon run cmd/main   # 実行
moon test           # テストを実行
```

オンラインで試す：{{T}} · ダウンロードと IDE 設定：{{M /download/}}

## 言語の特徴 {#features}

- **式指向**：`if`、`match`、ループはいずれも値を返します。関数本体の最後の式がそのまま戻り値になります。
- **デフォルトで参照セマンティクス**：配列、Map、`mut` フィールドを持つ構造体は参照で渡されます。プリミティブ型は `Ref[T]` で明示的に可変にします。
- **ライフタイム注釈なし**：GC があり、所有権システムもないため、学習曲線は Rust より緩やかです。
- **チェック付きエラー**：関数は `raise E` で送出しうるエラーを宣言し、コンパイラが呼び出し側に処理か伝播を強制します。
- **マルチバックエンド**：1 つのモジュールで native と wasm/js のパッケージを混在させ、ドメインモデルを共有できます。
- **高速コンパイル・小さな成果物**：公式ベンチマークはコンパイル速度と Wasm 成果物のサイズを重視しています。

## 凡例 {#legend}

| 記号 | 意味 |
|---|---|
| {{L language/index.html}} | **言語リファレンス**（docs.moonbitlang.com）へのリンク |
| {{T}} | **オンラインプレイグラウンド**（tour.moonbitlang.com）へのリンク |
| {{A builtin/}} | **標準ライブラリ API**（mooncakes.io）へのリンク |
| {{P moonbitlang/x}} | **mooncakes パッケージ**ページへのリンク |
| {{G index.html}} | **チュートリアル**へのリンク |
| {{D index.html}} | **ツールチェーンドキュメント**へのリンク |
| {{M}} | **MoonBit 公式サイト**へのリンク |
| {{bad}} | **誤った例**またはよくある落とし穴 |
| {{dep}} | **非推奨**。新しいコードでは使わない |
| {{exp}} | **実験的**機能。変更される可能性がある |
| {{hot}} | **推奨**の使い方 |
| {{note 1}} | 脚注 |

## 本ページの約束 {#conventions}

- コードブロック中の `...` は省略された実装詳細を表します。
- `T?` は `Option[T]` の略記で、`T` は任意の型です。
- {{exp}} が付いた内容はバージョン間で調整される可能性があります。ツールチェーンを更新したら `moon check` の結果に従ってください。
- 型名はデフォルトで `UpperCamel`、値と関数はデフォルトで `lower_snake`、enum のコンストラクタは大文字で始める必要があります。
