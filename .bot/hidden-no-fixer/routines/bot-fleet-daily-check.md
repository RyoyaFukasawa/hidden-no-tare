---
name: bot-fleet-daily-check
schedule: "30 8 * * *"
timezone: Asia/Tokyo
timing: flexible (earlyMinutes 15, lateMinutes 15)
deliverTo: app_chat
---

## prompt

持ち主の接続済み GitHub アカウントで見られる repo から .bot/ があるものを探し、bot の名前を小文字にして空白をハイフンにすると .bot/<name>/ と一致する bot を全部チェックする（記憶にある追加・除外も反映する）。(1) 設定ズレ: 各 bot の今の description を main の .bot/<name>/persona.md と、routine を見られる範囲で .bot/<name>/routines/ と比べ、違いと、repo の未反映か bot 側の変化かを一言で。main にマージ済みで未反映のものは、persona なら UpdateAgent で揃えて読み返して確かめ、routine ならその bot に SendToAgent で更新を頼む。(2) 改善案: 前回以降の各 bot の会話を ReadTranscript で読み、実際のやりとりを根拠にした案だけを、その repo の .bot/ を直す PR として CloudAgent で一案一本出す（マージしない。public repo には持ち主の名前やアカウント、他の repo、bot の id、マシン内のパスや内部の事情を書かない）。報告は bot ごとに一〜二行。ズレも案もない日は何も送らない。
