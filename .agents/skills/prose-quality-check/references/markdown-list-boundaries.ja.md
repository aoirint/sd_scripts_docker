# Markdown のリスト区切り

## 根拠

[CommonMark 0.31.2 のリスト規則](https://spec.commonmark.org/0.31.2/#lists) は、
リストの境界と項目間の空きを区別する。
[例 306](https://spec.commonmark.org/0.31.2/#example-306) では、同じ記号の項目間に
複数の空行があっても、一つのルーズリスト（loose list）になる。
[例 308](https://spec.commonmark.org/0.31.2/#example-308) では、ブロックを挟むと
リストが分かれる。文章では、意味のある見出しか段落を境界に使う。

## 再検証

次の入力をそれぞれ単独でレンダリングする。一つ目の期待結果は箇条書きリスト一つ。
二つ目は見出しを挟んだ箇条書きリスト二つ。見た目の間隔だけでなく、ブロック構造か
HTML を確認する。

```markdown
- Lint the files

- Publish the package
```

```markdown
- Lint the files

## Release

- Publish the package
```

通常の文章では段落間に空行を使う。Markdown を拡張した処理系では、その処理系の
実際の出力を別途確認する。
