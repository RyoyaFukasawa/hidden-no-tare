# no-comments-swift

SwiftLint の `parent_config` に、この implant の `.swiftlint.yml` を書くと、`//` と `/* */` のある Swift は error で落ち、コメントの無い Swift は通る。文字列の中の URL は落ちない。

## Sub-features

- `parent-local` は、チェックアウトの `.swiftlint.yml` を相対パスで親にする。
- `parent-remote` は、README の raw URL を親にする。
- `lint-forbidden` は、コメントのあるファイルを、禁止のエラー文で落とす。
- `lint-clean` は、コメントの無いファイルを、終了コード 0 で通す。

## How to get to it (user POV)

- 利用側の `.swiftlint.yml` に、`parent_config: https://raw.githubusercontent.com/RyoyaFukasawa/hidden-no-tare/main/implants/no-comments-swift/.swiftlint.yml` を書く。
- そのディレクトリで `swiftlint lint` を実行する。

## Driving it with shell

Preconditions:

- doctor が終了コード 0 である。
- `swiftlint version` が返り、バイナリは `swiftlint-static` ではない。
- サンプルは空で、SwiftLint を起動するカレントディレクトリがそのサンプルである。

- **ローカルの親を書く。** サンプルの `.swiftlint.yml` の `parent_config` を、`realpath --relative-to` で出した、`implants/no-comments-swift/.swiftlint.yml` への相対パスにする。
- **ファイルを書く。** `Forbidden.swift` は先頭が `// 残った` で、次の行が `let value = 1` である。`Clean.swift` は `let value = 1`、文字列 `"https://example.com/a"`、そして `greet` だけである。コメントは書かない。
- **コメントを落とす。** サンプルをカレントにして `swiftlint lint --config .swiftlint.yml Forbidden.swift --no-cache` を実行する。終了コードは 0 以外である。エラー文 `コメントは禁止です。回避策を説明したくなったら、まず症状を再現して根本原因を直してください。` が出る。
- **きれいなコードを通す。** 同じカレントで `swiftlint lint --config .swiftlint.yml Clean.swift --no-cache` を実行する。終了コードは 0 である。同じエラー文は無い。
- **README の URL を別の空ディレクトリで書く。** 導入元が readme のときだけ行う。`.swiftlint.yml` は次である。

```yaml
parent_config: https://raw.githubusercontent.com/RyoyaFukasawa/hidden-no-tare/main/implants/no-comments-swift/.swiftlint.yml
remote_timeout: 10
remote_timeout_if_cached: 10
```

- **URL でも同じ2ファイルを見る。** 同じ `Forbidden.swift` と `Clean.swift` に、同じ `swiftlint lint` を実行する。落ち方と通り方は、ローカルの親と同じである。
- **取得の副作用を見る。** リモートを起動したディレクトリに `.swiftlint/RemoteConfigCache/v1/` があり、`.gitignore` に `.swiftlint/RemoteConfigCache` の行がある。一覧を証拠にコピーしてからサンプルを消す。
- **Proof.** ローカルとリモートの、それぞれの forbidden と clean の command、stdout、stderr、exit を残す。導入元が checkout のときは、リモートは実行しない。未実行であることを証拠に書き、ローカルの成功でリモートを検証済みにしない。

## Gotchas

- ローカルの `parent_config` は、設定ファイルがあるディレクトリからの相対パスである。`https://` で始まる値だけがリモートである。
- キャッシュと `.gitignore` の追記は、設定ファイルの場所ではなく、SwiftLint を起動したディレクトリにできる。別のディレクトリで起動すると、副作用を見落とす。
- 既定のタイムアウトは、キャッシュが無いとき 2 秒である。URL の確認では `remote_timeout` と `remote_timeout_if_cached` を 10 にする。
- 違反の終了コードは 0 以外である。SwiftLint 0.65.1 では 2 だった。1 だけを成功の条件にしない。
- `swiftlint-static` は SourceKit を切ってあり、このルールを飛ばすか、落ちる。`swiftlint version` が返ることだけでは、SourceKit 付きとは限らない。コメントが黙って通ったら、バイナリを疑う。
- 既定のルールは親を書いても残る。きれいなファイルに、行の長さや余分な空白で落ちるものを書かない。
