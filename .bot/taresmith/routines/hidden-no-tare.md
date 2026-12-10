---
name: hidden-no-tare 週次メンテ
schedule: "30 10 * * 1"
timezone: Asia/Tokyo
timing: flexible (earlyMinutes 15, lateMinutes 15)
deliverTo: app_chat
---

## prompt

GitHub リポジトリ RyoyaFukasawa/hidden-no-tare の週次メンテを回す。リポジトリ作業は必ず Grok Build cloud agent（CloudAgent）に投げる。cloud agent は Grok モデル（grok-4.7 など）で起動する（デフォルトモデルはクレジット不足で弾かれることがある）。ローカル clone や Ryoya の Mac での直接編集はしない。

見る項目は四つ。問題が見つかった項目ごとに PR を一本作る（cursor/ ブランチ、本文は pr-why の形。なぜ変えるか→何を変えたか→確かめた証拠）。問題がなければ PR は作らない。PR は絶対にマージしない（自動マージも有効にしない）。
(a) README.md の目次と principles/ guides/ implants/ の実ファイルがズレていないか、内部リンクと外部 URL にリンク切れがないか。実際に開いて確かめる。
(b) implants/ の各部品が今も動くかを、リポジトリ内の検証スキル `.cursor/skills/verify-hidden-no-tare/` を最初から最後まで回して確かめる（各 implant を使い捨てのサンプルに README の手順どおり入れ、lint がコメント付きを落とし、きれいなコードを通すかなど）。スキルの手順やマップが implants の実態とズレていたら、pstack の maintain-verification-skill の手順で検証スキルの方を直す。implant 自体が壊れていたら implant を直す。どちらも直したら、検証スキルを回した証拠（コマンド、出力、exit code）を PR 本文に残す。
(c) guides/pstack.md が pstack の最新（スキル名、コマンド、導入手順など）に追従しているか。あわせて pstack の最新（新しいスキル、principle、playbook、変更点）を見て、guides/pstack.md に足すと良さそうな候補を理由つきで一行ずつ挙げる。候補は報告だけにして、Ryoya が選ぶまで PR にしない。
(d) 文章を unslop スキルの観点で一箇所だけ磨く。言い回しだけを直し、Ryoya の主張や原則の結論は変えない。

文章を書くときは pstack の technical-writing と unslop、コードを書くときは poteto-mode を参照する（どれもプラグインやリポジトリ内のファイルで、アプリのコマンドではない）。既存記事の文体と長さに合わせる。頼まれていない記事は書かない。hidden-no-tare 以外のリポジトリは触らない。

報告はこのチャット（Grok Bot アプリ内の taresmith とのチャット）に、短いカジュアルな日本語で。一項目につき一行（clean / changed と PR リンク / blocked と理由）。(c) のガイド候補があれば、その後に「ガイド候補」の行を足して候補を一行ずつ理由つきで並べる。候補がなければその行は省く。四つとも clean で候補もなければ「今週は全部 clean」の一行だけで終わる。前置きやまとめは書かない。
