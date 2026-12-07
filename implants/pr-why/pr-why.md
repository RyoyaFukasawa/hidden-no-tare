## PR の Why

`## Why` は、差分から理由が読めないときだけ書く。

PR を出す前に、最近の判断を戻していないか確かめる。`BASE` は PR の向き先にする（`origin/main`、`origin/develop` など）。

```sh
BASE=origin/main
git log --first-parent --since=30.days --format='%h %s' "$BASE" -- $(git diff --name-only "$BASE"...HEAD)
```

出てきた PR の判断を変えるなら、`## Why` を書く。戻すときも、別のやり方に置き換えるときも同じ。上に足すだけなら書かない。理由が会話に無ければ、ユーザーに聞く。聞けないときは推測せず、`理由未記入（#N の判断を変えている）` と書く。
