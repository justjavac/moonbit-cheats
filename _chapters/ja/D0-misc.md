# その他 {#misc}

## 公式リソース {#links}

| リソース | アドレス |
|---|---|
| 公式サイトとダウンロード | [moonbitlang.com](https://www.moonbitlang.com) |
| 言語ドキュメント | [docs.moonbitlang.com](https://docs.moonbitlang.com/en/latest/index.html) |
| オンラインプレイグラウンド | [tour.moonbitlang.com](https://tour.moonbitlang.com) |
| 標準ライブラリ API | [mooncakes.io/docs/moonbitlang/core](https://mooncakes.io/docs/moonbitlang/core/) |
| パッケージリポジトリ | [mooncakes.io](https://mooncakes.io) |
| ブログと週報 | [moonbitlang.com/blog](https://www.moonbitlang.com/blog/) |
| 標準ライブラリのソース | [github.com/moonbitlang/core](https://github.com/moonbitlang/core) |
| Agent スキル | [github.com/moonbitlang/skills](https://github.com/moonbitlang/skills) |

## 本ページについて {#about}

| 項目 | 説明 |
|---|---|
| 内容 | MoonBit の構文、標準ライブラリ、ツールチェーン、慣用法のチートシート。 |
| 検証 | 主要なコード例は本リポジトリの `examples/` で `moon check` / `moon test` によりコンパイル検証している。 |
| ジェネレータ | [Fus](https://github.com/justjavac/fus) で構築。`tools/prepare.mbtx` が `_chapters/` 配下の 4 言語のソースを前処理し、Fus が `/`、`/zh-tw/`、`/en/`、`/ja/` を出力する。 |
| 言語 | 简体中文、繁體中文、English、日本語。右上で切り替えられ、アンカーは各言語で共通。 |
| コンテンツのライセンス | CC BY-SA 4.0。 |
| コードのライセンス | Apache-2.0。 |
| ツールチェーン | `moonc 1.0.0-rc2`。 |

## 印刷と PDF {#print}

| 操作 | 説明 |
|---|---|
| 右上のプリンタボタンをクリック | ブラウザの印刷ダイアログを開く（ツールチップは「印刷 / PDF 出力」）。狭い画面では「その他の設定」パネル内にある。 |
| ショートカット <kbd>P</kbd> | 同上。 |
| 送信先で「PDF に保存」を選ぶ | A4 単段、操作要素を取り除いた印刷版が得られる。 |
| 印刷スタイル | ナビゲーション、検索バー、ボタンを自動で隠し、先頭に 3 段組の簡易目次を残し、文字サイズを詰め、表はページをまたいでも行が途切れない。 |

> **ヒント** — 印刷版は A4 単段で組まれ、アーカイブやオフライン閲覧に向きます。2 段の小冊子が必要なときは、印刷ダイアログで拡大率と余白を調整してください。

## コントリビューション {#contributing}

| 方法 | 説明 |
|---|---|
| 誤りの報告 | 章のアンカー + 期待する動作 + 実際の出力を指摘する。 |
| 内容の修正 | 該当言語のソースを編集する（簡体字は `_chapters/*.md`、他は `_chapters/{zh-tw,en,ja}/`）。併せて `examples/` にコンパイル可能な例を追加する。 |
| 章の追加 | `_chapters/NN-name.md` を新規作成し、`# 見出し {#anchor}` で始めれば目次に入る。他の 3 言語にも同名ファイルを置く。 |
| ローカルプレビュー | `./build.sh` を実行し、`public/index.html` を開く。 |
