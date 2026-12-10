# hidden-no-tare の検証マップ

このディレクトリが、implant の振る舞いを検証するときの正本である。先にこの索引を読み、対象のファイルの手順で drive する。

## Baseline preconditions

- リポジトリのルートで `scripts/doctor.sh` を実行し、終了コード 0 である。
- サンプルは空のディレクトリから作る。パスは `/tmp/verify-hidden-no-tare-$RUN_ID` の下である。hidden-no-tare の作業ツリーには作らない。
- 導入元は、`implants/no-comments`、`implants/no-comments-swift`、`implants/pr-why` が `origin/main` と一致するときは README の公開コマンド、一致しないときはチェックアウトである。
- `swiftlint` は PATH にあり、SourceKit を使うバイナリである。`swift` も PATH にある。
- この実行が起動していないサンプルは drive しない。

## Driving conventions

- 各機能は、別の空ディレクトリから始める。
- コマンドはファイルに書いたとおりに実行する。引用符とフラグは変えない。
- 証拠は `.cursor/skills/verify-hidden-no-tare/evidence/<run-id>/` に残す。cleanup で消さない。
- サンプルだけを消す。プロセス名では殺さない。

## Proof and skip reporting

- コマンド、標準出力、標準エラー、終了コードを残す。
- lint は、コメント付きが落ちることと、コメントの無いコードが通ることを、両方残す。
- リモートの SwiftLint 設定は、サンプルにできたキャッシュと `.gitignore` の追記も残す。
- 公開の main を入れる実行は、チェックアウトの未コミット変更を証明したことにしない。
- 飛ばした入口は、別の入口の成功で検証済みにしない。

## Feature entry contract

各機能ファイルは、見出しのあとに、利用者から見える振る舞いを1段落で書く。そのあと H2 は次の4つだけ、この順である。

1. `Sub-features`
2. `How to get to it (user POV)`
3. `Driving it with shell`
4. `Gotchas`

## Features

- [no-comments](./no-comments.md) は、ESLint の導入と、コメントの拒否、コメントの無いコードの通過である。
- [no-comments-swift](./no-comments-swift.md) は、SwiftLint の `parent_config` と、同じ拒否と通過である。
- [pr-why](./pr-why.md) は、スキルの導入と、`related-prs.sh` が足し算では何も出さず、消した行の PR は出すことである。
