# PR の Why

PR を出すエージェントに、必要なときだけ Why を書かせる。下のルールを、利用側の `AGENTS.md` か `CLAUDE.md` に貼る。

## ルール

````markdown
## PR の Why

`## Why` は、差分から理由が読めないときだけ書く。

PR を出す前に、最近の判断を戻していないか確かめる。

```sh
git log --first-parent --since=30.days --format='%h %s' origin/main -- $(git diff --name-only origin/main...HEAD)
```

出てきた PR と今回の変更が逆向きなら、`## Why` を書く。理由が会話に無ければ、ユーザーに聞く。聞けないときは推測せず、`理由未記入（#N を戻している）` と書く。
````

## なぜか

ADR は作らない。理由は、変更と同じ PR に置く。

Why を全部の PR で必須にすると、中身のない Why が増える。理由が一番失われるのは、最近の判断を戻すときである。そこだけを機械で見つけ、書かせる。
