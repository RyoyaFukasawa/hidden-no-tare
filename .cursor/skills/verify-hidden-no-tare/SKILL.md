---
name: verify-hidden-no-tare
description: hidden-no-tare の implant（no-comments、no-comments-swift、pr-why）を、使い捨てのサンプルへ各 README の手順で入れ、シェルから lint と related-prs.sh の効き目を確かめる。UI は無い。implant を変えたあとに使う。
---

# hidden-no-tare を検証する

このリポジトリの表面は、プロジェクトへ埋め込んで使う implant である。サーバは無い。検証は、空のディレクトリへ README の手順で入れ、コメントの lint と `related-prs.sh` を実行し、終了コードと出力を残す。

対象は次の3つだけである。

- `implants/no-comments`
- `implants/no-comments-swift`
- `implants/pr-why`

マップは `features/` にある。1 implant が 1 ファイルである。

## Launch

起動は、使い捨てのサンプルを空のディレクトリに作ることである。常駐プロセスは残さない。

リポジトリのルートで次を実行する。

```sh
.cursor/skills/verify-hidden-no-tare/scripts/verify.sh
```

準備ができた状態は、doctor が終了コード 0 で、サンプルの中で次が返ることである。

- `pnpm exec eslint --version` が返る（no-comments を入れたあと）
- `swiftlint version` が返る
- 入れた `related-prs.sh` が実行できる

`verify.sh` はサンプルを `/tmp/verify-hidden-no-tare-$RUN_ID` に作る。`RUN_ID` の既定は UTC の時刻と PID である。同じ検証を重ねてもディレクトリは共有しない。hidden-no-tare の作業ツリーには入れない。

`origin/main` と `implants/no-comments`、`implants/no-comments-swift`、`implants/pr-why` の差分が空なら、導入元は README の公開コマンドである。差分があるときは、その公開コマンドは main を入れてしまい、このチェックアウトを証明しない。そのときは導入元だけをチェックアウトに替える。形は README のままである。

- no-comments: `pnpm add -D "git+file://$ROOT#path:/implants/no-comments"`
- no-comments-swift: `parent_config` を、サンプルから `implants/no-comments-swift/.swiftlint.yml` への相対パスにする。リモート URL は走らせない
- pr-why: `npx --yes skills add "$ROOT" --skill pr-why -a cursor -y`

pnpm の git 依存は、コミットされたツリーを入れる。未コミットの編集は入らない。差分があるのに未コミットなら、先にその implant をコミットしてから検証する。

## Doctor

読むだけである。サンプルは作らない。

```sh
.cursor/skills/verify-hidden-no-tare/scripts/doctor.sh
```

終了コード 0 のときだけ、その環境で drive してよい。次が揃っていることを見る。

- `git`、`node`、`pnpm`、`npx`、`swift`、`swiftlint`、`realpath` が PATH にある
- `swift --version` と `swiftlint version` が返る
- 上の3 implant の README と、導入に使うファイルがある

`swiftlint` は SourceKit を使うバイナリである。`swiftlint-static` は `match_kinds` を飛ばすか、落ちる。Linux では `swift` が同じ PATH から見え、ツールチェインの `libsourcekitdInProc.so` を読めること。doctor が失敗したら、直し方を implant の中に書かず、足りないコマンドを報告して止まる。

## Drive

`scripts/verify.sh` が、マップの3機能をすべて drive する。1機能だけ見るときは、対応する `features/*.md` のコマンドを、空のサンプルでそのまま実行する。

どの機能も、次を両方残す。

- やって見せたコマンド、標準出力、標準エラー、終了コード
- その結果として残った状態（lint のエラー文、空の出力、導入されたファイル）

禁止コメントのエラー文は、どの implant もこれである。

```text
コメントは禁止です。回避策を説明したくなったら、まず症状を再現して根本原因を直してください。
```

判定は次だけである。

- コメントのあるファイルは、終了コードが 0 以外で、この文が出る
- コメントの無いファイルは、終了コード 0 で、この文が出ない
- pr-why は、足しただけの差分では何も出さず、消した行または書き換えた行については、その行を入れたコミットを出す。日付が古くても出す

ESLint 10 を並べたときの peer 警告は記録する。警告の有無では失敗にしない。lint の終了コードとエラー文で判定する。警告を消すために implant は変えない。

## Evidence

証拠のディレクトリは次である。

```text
.cursor/skills/verify-hidden-no-tare/evidence/<run-id>/
```

1コマンドにつき、次の4ファイルを書く。

- `<name>.command` — 実行時の cwd と、引用符付きのコマンド
- `<name>.stdout`
- `<name>.stderr`
- `<name>.exit` — 終了コードだけ

`summary.txt` に `PASS` と `FAIL` を足し、最後に implant ごとの `pass` または `fail` と、`result: pass` または `result: fail` を書く。`source.txt` に、導入元が `readme` か `checkout` かと、HEAD を書く。

モックは使わない。pnpm、ESLint、SwiftLint、`npx skills`、`git blame` を、サンプルの中で本当に動かす。

## Cleanup

`verify.sh` は終了時に、その実行が作ったサンプルディレクトリだけを `rm -rf` する。プロセス名では殺さない。常駐はさせない。

証拠ディレクトリは消さない。サンプルの中の SwiftLint キャッシュも、`.gitignore` への追記も、サンプルごと消える。消す前に、リモート設定のキャッシュ一覧と `.gitignore` を証拠へコピーする。

cleanup のあと、証拠の `summary.txt` と、各 lint の `.exit` が残っていることを確認する。残っていなければ、その実行は失敗である。

## Helpers

どちらも実行できる。引数は無い。リポジトリのルートから、次のパスで呼ぶ。

```sh
.cursor/skills/verify-hidden-no-tare/scripts/doctor.sh
.cursor/skills/verify-hidden-no-tare/scripts/verify.sh
```

`EVIDENCE` と `SAMPLE` と `RUN_ID` を置くと、その場所を使う。置かないときは、上の既定である。

マップが古くなったら `/maintain-verification-skill` を使う。
