## PR の Why

`## Why` は、差分から理由が読めないときだけ書く。

PR を出す前に、最近の判断を戻していないか確かめる。

```sh
git log --first-parent --since=30.days --format='%h %s' origin/main -- $(git diff --name-only origin/main...HEAD)
```

出てきた PR と今回の変更が逆向きなら、`## Why` を書く。理由が会話に無ければ、ユーザーに聞く。聞けないときは推測せず、`理由未記入（#N を戻している）` と書く。
