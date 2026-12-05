# コメントを禁止する

ソースコードのコメントを、SwiftLint の `custom_rules` で落とす。利用側は `parent_config` に、このファイルの raw URL を書く。`implants` は、プロジェクトへ埋め込んで使う部品である。

## 止めるもの

`//` と `/* */`。`///` と `/** */` のドキュメントコメントも、`TODO` も同じである。

`match_kinds` はコメントの種類だけを見る。`comment`、`comment.mark`、`comment.url`、`doccomment`、`doccomment.field`。文字列の中の `//`（URL など）はコメントではないので、落ちない。

エラー文は、禁止で終わらせない。直し方を返す。

```text
コメントは禁止です。回避策を説明したくなったら、まず症状を再現して根本原因を直してください。
```

SwiftLint は、ルール名を前後に付ける。`severity` は `error`。

## なぜか

[ESLint 版の「なぜか」](../no-comments/README.md#なぜか) と同じである。正本はあちらに置く。

## 導入

利用側の `.swiftlint.yml` に、このディレクトリの `.swiftlint.yml` を `parent_config` として書く。値は `https://` で始める。SwiftLint は、`http://` または `https://` で始まる値だけを、リモートの設定として読む。ローカルパスは、その設定ファイルがあるディレクトリからの相対パスである。

```yaml
parent_config: https://raw.githubusercontent.com/<user>/hidden-no-tare/main/implants/no-comments-swift/.swiftlint.yml
```

`<user>` は、[ESLint 版の導入](../no-comments/README.md#導入) にある `github:` のユーザーと同じである。リポジトリは `hidden-no-tare`、ブランチは `main`、パスは `implants/no-comments-swift/.swiftlint.yml` である。

リモートの親は、さらにリモートの親を参照できる。ローカルパスの参照はできない。このファイルは `custom_rules` だけを足す。SwiftLint の既定のルールは、そのまま動く。

子で `only_rules` を書くときは、`no_comments` を列に入れる。入れないと、このルールは走らない。`custom_rules` という識別子を子の `only_rules` に書いても、親にあるこのルールは有効にならない。SwiftLint 0.65.1 で確認した。

取得のたびに、SwiftLint はリモートを取りにいく。取れたら、起動したディレクトリの `.swiftlint/RemoteConfigCache/v1/` に保存し、次に取れたとき上書きする。タイムアウトすると、キャッシュがあればそれを使い、無ければ失敗する。キャッシュがあるときの既定は 1 秒、無いときは 2 秒である。`remote_timeout` と `remote_timeout_if_cached` で変える。1 秒で取り損ねると、`main` の更新は届かない。届かせるには、そのキャッシュを消すか、タイムアウトを伸ばす。

キャッシュも、`.gitignore` への追記も、設定ファイルの場所ではなく、SwiftLint を起動したディレクトリに対して行う。`.gitignore` が無ければ作り、`.swiftlint/RemoteConfigCache` の行を足す。

出典は SwiftLint 0.65.1 の README「Child/Parent Configs (Remote)」（https://github.com/realm/SwiftLint/blob/0.65.1/README.md#childparent-configs-remote）と、`Configuration+Remote.swift`（https://github.com/realm/SwiftLint/blob/0.65.1/Source/SwiftLintFramework/Configuration/Configuration%2BRemote.swift）。

## 許可リスト

通すのは、ツールが読まないと壊れるものだけである。コメントの先頭（`//` または `/*` と、その直後の空白）が、次のどちらかであるときだけ通す。

- `swiftlint:disable` と `swiftlint:enable`。`:next`、`:this`、`:previous` も同じ。空白が無くても通す。うしろのルール名と、` - ` に続く説明は、指示の一部である。`all` も SwiftLint の指示なので通す。書いたあとの行は、SwiftLint がその指示どおりに止める。
- `swift-tools-version:` のあとに、バージョンだけが続く行。`Package.swift` の先頭を Swift Package Manager が読む。ツールバージョンは、この行でしか宣言できない。バージョンのうしろに文章が続く行は、落とす。

通さない。

- `MARK:`、`TODO`、`FIXME`。Xcode のジャンプバーや、人間向けの印である。無くてもビルドも SwiftLint も壊れない。ESLint 版が `TODO` を落とすのと同じである。
- `swiftformat:`、`swift-format-ignore`、`periphery:`、`sourcery:`。ESLint 版が `prettier-ignore` を既定で落とすのと同じである。

ファイル先頭の shebang（`#!`）は許可リストには入れない。ファイルが `#!` で始まるとき、SwiftLint は 1 行目の違反を無視する。2 行目以降のコメントは落とす。

ESLint 版の `allow` に当たる口は無い。子で `custom_rules.no_comments` を書くと、親のルールは置き換わる。許可だけは足せない。

## 確認

このディレクトリで `./check.sh`。`swiftlint` を PATH から呼ぶ。

`fixtures/forbidden.swift` は error で落ち、エラー文が出る。`fixtures/allowed.swift` は通る。URL を含む文字列、`swiftlint:disable`、`swift-tools-version:` がここにある。同じサンプルを、ローカルの `parent_config` でも見る。

引数に raw URL を渡すと、その URL を `parent_config` にして、同じサンプルを見る。キャッシュと `.gitignore` の追記は、一時ディレクトリで起きる。

```sh
./check.sh https://raw.githubusercontent.com/<user>/hidden-no-tare/<ref>/implants/no-comments-swift/.swiftlint.yml
```

Linux の公式 zip（`swiftlint_linux_amd64.zip`）には二つのバイナリがある。`swiftlint` は SourceKit を使う。`swiftlint-static` は SourceKit を切ってあり、このルールを飛ばすか、落ちる。`match_kinds` は SourceKit の構文種別を見るので、動くのは前者である。`libsourcekitdInProc.so` は Swift ツールチェインにあり、`LINUX_SOURCEKIT_LIB_PATH` か、`swift` 実行ファイルから辿った `lib` から読まれる。
