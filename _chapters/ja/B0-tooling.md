# ツールチェーン {#tooling}

`moon` という 1 つのコマンドが、新規作成、ビルド、実行、テスト、フォーマット、ドキュメント、公開をカバーします。追加のパッケージマネージャやビルドスクリプトはありません。

## よく使うコマンド {#commands}

| コマンド | 説明 |
|---|---|
| `moon new hello` | 新しいモジュールを作成。実行可能な最小プロジェクトを生成する。 |
| `moon check` | 型チェック。バイナリは生成しない。最も速い内側のフィードバック。 |
| `moon check --target all` | すべてのバックエンドでチェック。 |
| `moon build` | 現在のモジュールをビルド。 |
| `moon build --target js --release` | バックエンドと最適化モードを指定。 |
| `moon run cmd/main` | 実行可能パッケージを実行。 |
| `moon test` | すべてのテストを実行。 |
| `moon test -u` | `inspect` のスナップショットを更新。 |
| `moon test -p path/to/package` | 指定したパッケージだけをテスト。フラグは複数回指定できる。 |
| `moon test path/to/file.mbt` | 指定したファイル内のテストだけを実行。 |
| `moon test -i 3` | 3 番目のテストだけを実行。単一ファイルのときに使い、`0-2` のような左端を含む右端を含まない範囲も指定できる。 |
| `moon fmt` | コードをフォーマットする。 |
| `moon fix` | 診断に付属する修正を適用する（実験的）。一部の非推奨構文と API を自動移行できる。 |
| `moon info` | `.mbti` インターフェースファイルを生成し、API の変化を確認する。 |
| `moon doc --serve` | ローカルでドキュメントサーバを起動（デフォルトは 127.0.0.1:3000）。 |
| `moon add moonbitlang/x` | 依存を追加し、`moon.mod` に書き込む。 |
| `moon remove moonbitlang/x` | 依存を削除。 |
| `moon tree` | 依存ツリーを表示。 |
| `moon clean` | ビルド成果物を削除。 |
| `moon bench` | ベンチマークを実行。 |
| `moon coverage analyze` | テストカバレッジを分析。 |
| `moon login` / `moon publish` | ログインして mooncakes.io へ公開。 |
| `moon upgrade` | ツールチェーンを更新。 |

## プロジェクト構成 {#anatomy}

```text
hello/
├── moon.mod              # モジュールのメタデータ（名前、バージョン、依存）
├── moon.pkg              # ルートパッケージの設定
├── hello.mbt             # ルートパッケージのソース
├── hello_test.mbt        # ブラックボックステスト：公開 API しか呼べない
├── hello_wbtest.mbt      # ホワイトボックステスト：パッケージ内の非公開メンバーにアクセスできる
├── cmd/
│   └── main/
│       ├── moon.pkg      # pkgtype(kind: "executable")
│       └── main.mbt      # fn main { ... }
├── src/
│   ├── moon.pkg
│   └── lib.mbt
└── _build/               # ビルド成果物（コミットしない）
```

| ルール | 説明 |
|---|---|
| 1 ディレクトリ = 1 パッケージ | ディレクトリ直下に `moon.pkg` がないと認識されない。 |
| パッケージ名 = パス | 依存には `user/module/subdir` と書き、呼び出し時は `@subdir.func()` を使う。 |
| `*_test.mbt` | ブラックボックステスト。`pub` の API しか見えない。 |
| `*_wbtest.mbt` | ホワイトボックステスト。非公開の実装もテストできる。 |
| ファイル順は無関係 | 同一パッケージ内のファイル順はコンパイルに影響しない。 |
| `///\|` でトップレベルブロックを区切る | 公式はトップレベル項目を `///\|` で区切ることを推奨しており、ツールがブロック単位で処理できる。 |

## moon.mod {#moon-mod}

```text
name = "justjavac/hello"
version = "0.1.0"
readme = "README.md"
repository = "https://github.com/justjavac/hello"
license = "Apache-2.0"
keywords = [ "demo" ]
preferred_target = "js"
description = "sample module"
```

| フィールド | 説明 |
|---|---|
| `name` | 公開名。形式は `user/module`。 |
| `version` | セマンティックバージョニング。 |
| `preferred_target` | `moon run` / `moon test` のデフォルトバックエンド。 |
| `readme` / `repository` / `license` | 公開ページに表示される情報。 |
| 依存 | `moon add` で書き込む。バージョン番号を手で書く必要はない。 |

## moon.pkg {#moon-pkg}

```text
import {
  "justjavac/hello/src" @src,
  "moonbitlang/core/env",
}

pkgtype(kind: "executable")
```

| 設定 | 説明 |
|---|---|
| `import { "路径" @别名 }` | パッケージをインポート。別名を省略するとパスの最後の要素を使う。 |
| `import { ... } for "test"` | テストからのみ見える依存。 |
| `pkgtype(kind: "executable")` | 実行可能パッケージ。 |
| `pkgtype(kind: "foreign_library")` | シンボルをエクスポートするライブラリ。 |
| `options(targets: { ... })` | バックエンド別にソースファイルを絞り込む。 |
| `warnings = "-unused_value-unused_package"` | 指定した警告を無効化。 |

## テスト {#testing}

| 書き方 | 説明 |
|---|---|
| `test "name" { ... }` | 名前付きテストブロック。 |
| `test { ... }` | 無名テストブロック。 |
| `inspect(value, content="expected")` | スナップショットアサーション。`moon test -u` で自動更新。 |
| `inspect(value)` | まず空のままにし、`-u` を実行して実際の値を埋める。 |
| `debug_inspect(value, content=...)` | `Debug` で描画。配列・`Option`・`Map` などのコンテナに使う。 |
| `@json.json_inspect(value, content={ ... })` | 構造化スナップショット。出力が読みやすい。 |
| `assert_eq(a, b)` | 等値アサーション。失敗時は両辺を出力する。 |
| `assert_true(cond)` / `assert_false(cond)` | 真偽値アサーション。 |
| `test "panic ..." { ... }` | 慣例：名前が `panic` で始まるとクラッシュを期待する。 |
| `try Ok(f()) catch { e => Err(e) }` | エラーを送出する関数をテストする。 |

```moonbit
test "inspect" {
  let result = 1 + 1
  inspect(result, content="2")
  assert_eq(result, 2)
  assert_true(result > 1)
}
```

> **ヒント** — スナップショットテストは「振る舞いの変更」を目に見える diff に変えます。まず `moon test` で失敗を確認し、`moon test -u` で新しい値を受け入れ、最後にコードレビューでそのスナップショットの変化を確認してください。

## ドキュメントと公開 {#docs}

| 書き方 / コマンド | 説明 |
|---|---|
| `/// doc comment` | API ドキュメントを生成。中のコードブロックは `moon test` で検査される。 |
| `moon doc --serve` | ローカルでドキュメントをプレビュー。 |
| `moon info` | `.mbti` を更新し、公開 API が意図せず変わっていないか確認。 |
| `moon login` | mooncakes.io アカウントにログイン。 |
| `moon publish` | 現在のバージョンを公開。 |
| `moon add user/pkg@0.1.0` | 指定したバージョンを参照。 |

> **注意** {{bad}} — `_build/` をリポジトリにコミットしないでください。ビルド成果物とインターフェースファイルは `moon` で再生成すべきものです。
