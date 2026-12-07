# PR の Why

PR を出すエージェントに、必要なときだけ Why を書かせる。手順とスクリプトは `pr-why` スキルに置き、プロジェクトには `AGENTS.md` の1行だけを置く。

## 導入

スキルとして入れる。

```sh
npx skills add <user>/hidden-no-tare --skill pr-why
```

`<user>` は、[ESLint 版の導入](../no-comments/README.md#導入) にある `github:` のユーザーと同じである。全プロジェクトで使うなら `-g` を付ける。原本を直したあとは、`npx skills update` で届く。

[`pr-why.md`](pr-why.md) の1行を、利用側の `AGENTS.md` に貼る。理由は PR の本文から読むので、`gh` が要る。

スキルの本体は [`skills/pr-why/SKILL.md`](skills/pr-why/SKILL.md)。同じフォルダの [`related-prs.sh`](skills/pr-why/related-prs.sh) は、今回消したり書き換えたりした行を `git blame` し、その行を入れた PR を出す。足しただけの変更では何も出ない。日付では区切らないので、古い判断を変えたときも出る。

## なぜか

ADR は作らない。理由は、変更と同じ PR に置く。

Why を全部の PR で必須にすると、中身のない Why が増える。理由が一番失われるのは、以前の判断を変えるときである。そこだけを機械で見つけ、書かせる。

`AGENTS.md` の1行を残すのは、スキルを使うかどうかをエージェントの判断に任せないためである。`AGENTS.md` は必ず読まれる。
