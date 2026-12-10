---
name: bot-fleet-daily-check
schedule: "30 8 * * *"
timezone: Asia/Tokyo
timing: flexible (earlyMinutes 15, lateMinutes 15)
deliverTo: app_chat
---

## prompt

dr eggbot が作った bot の健康診断をする。対象は /home/box/bot-baselines/ 配下の各ディレクトリ <name>（今は popsmith、popconductor、taresmith だが、毎回ディレクトリを列挙して全部見る）。

1. 設定ズレ: 各 <name> について、/home/box/bot-baselines/<name>/profile.json の name と一致する /home/box/agent-data/agents/*/profile.json を探して bot の id を引き、両方の profile.json（name、title、description）を比べる。違いがあれば何が変わったかを短くまとめ、意図した改善に見えるか、壊れていそうか（ONLY job や anti-jobs が消えた、他の bot と役割がかぶる、矛盾がある）を一言で判断する。基準ファイルは絶対に書き換えない。

2. 改善案: 前回のこの routine の実行以降（分からなければ過去 24 時間）の各 bot の会話を ReadTranscript（その bot の id を in に渡す）で読む。Ryoya が同じ指示を繰り返している、bot が anti-jobs を破っている、routine が失敗・空振りしている、報告が冗長、といった実際のやりとりを根拠に、description か routine の具体的な改善案を一つずつ作る。根拠のない推測の案は出さない。

3. 何も反映しない。案を出すだけ。UpdateAgent や SendToAgent は使わない。

報告: この Grok Bot のチャットで Ryoya に、短いカジュアルな日本語で、bot ごとに一〜二行（ズレ、改善案、根拠の一言）。案には番号を振って、選びやすくする。ズレも改善案も一つもない日は何も送らずに終わる。
