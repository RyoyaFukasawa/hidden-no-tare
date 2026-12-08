# pstack の導入

[pstack](https://github.com/cursor/plugins/tree/main/pstack) を使い始めるときに実行するスキル。最終更新: 2026-12-08。

足すのは必要になってから（[ハーネス原則](../principles/harness.md) 1）。最初は「最初に1回」の 1 と 2 だけでよい。

## 最初に1回

1. `/setup-pstack`（ユーザー単位）: 役割ごとのモデルと推論の予算を決める。Claude Code では `/pstack:setup-pstack`。結果は新しいチャットから効く
2. `/create-verification-skill`（プロジェクトごと）: エージェントがアプリを操作して変更を確かめる検証スキルを作る。`/setup-pstack` の最後にも作るか聞かれる。置き場所は `.cursor/skills/verify-<app>/` なので、別の場所に揃えるなら作るときに伝える
3. `/create-formal-verification-skill`（プロジェクトごと）: 並行処理、リトライ、状態機械、パーサーがあるときだけ作る

## 定期的に、または必要になったら

- `/maintain-verification-skill`: 検証スキルをアプリの今に合わせる。routine で毎日回す
- `/correct`: 同じ間違いが2回起きたら、仕組み、型や lint、テストで塞ぐ
- `/no-prose`: AGENTS.md やスキルの文章を点検し、仕組みにするか消す
- `/reflect`: 何かを学んだ作業の直後に、次の作業に効く教訓だけを拾う
