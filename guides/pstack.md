# pstack の導入

[pstack](https://github.com/cursor/plugins/tree/main/pstack) を使い始めるときに実行するスキル。最終更新: 2026-12-08。

足すのは必要になってから（[ハーネス原則](../principles/harness.md) 1）。最初は `/setup-pstack` と `/create-verification-skill` だけでよい。

## 最初に1回

### `/setup-pstack`

- いつ: pstack を入れた直後に、ユーザー単位で1回。Claude Code では `/pstack:setup-pstack`
- 効果: 実装やレビューなどの役割ごとに、使うモデルが決まる。新しいチャットから効く

### `/create-verification-skill`

- いつ: プロジェクトごとに1回。`/setup-pstack` の最後にも聞かれる
- 効果: エージェントがアプリを自分で起動して操作し、変更が動くかを確かめられるようになる。人が手で確かめなくてよくなる
- スキルは `.cursor/skills/verify-<app>/` に作られる。別の場所に揃えるなら、作るときに伝える

### `/create-formal-verification-skill`

- いつ: 並行処理、リトライ、状態遷移、パーサーのように、テストでは壊れるケースに届きにくいコードがあるとき
- 効果: 「同じジョブが同時に2回動かない」のような性質を、決めた範囲のすべてのケースで確かめられるようになる

## 定期的に、または必要になったら

### `/maintain-verification-skill`

- いつ: 毎日。routine で回す
- 効果: アプリが変わっても、検証スキルが古くならない

### `/correct`

- いつ: エージェントが同じ間違いを2回したとき
- 効果: その間違いを、仕組み、型や lint、テストで起きないようにする。プロンプトで毎回注意しなくてよくなる

### `/no-prose`

- いつ: AGENTS.md やスキルの文章が増えてきたとき
- 効果: 仕組みにできる文章は仕組みにし、効いていない文章は消す。エージェントが読む文章が減る

### `/reflect`

- いつ: 何かを学んだ作業の直後
- 効果: その会話の教訓のうち、次の作業に効くものだけが、スキルの改善案になる

## Grok Bot で使うなら

### [Dr Eggbot](https://x.ai/bot/93gOz3op1UQdBdbekQFLK)

- いつ: Grok Bot で pstack を使い始めるとき。自分の bot 一覧に加え、エンジニア役の bot を作ってもらう
- 効果: 作られた bot は、コードを書くとき自動で pstack を使う。毎回 `/poteto-mode` と打たなくてよくなる
- 作った bot に `/create-verification-skill` を実行させ、`/maintain-verification-skill` を毎日回す routine も設定させる
