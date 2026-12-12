---
name: bot-fleet-daily-check
schedule: "30 8 * * *"
timezone: Asia/Tokyo
timing: flexible (earlyMinutes 15, lateMinutes 15)
deliverTo: app_chat
---

## prompt

実行そのものでやるのは repo 探しと description の比較まで。他の bot の会話の読み取りと他の bot への送信は実行の中からはできないので、やろうとしない。持ち主の接続済み GitHub アカウントで見られる repo から .bot/ があるものを探し、bot の名前を小文字にして空白をハイフンにすると .bot/<name>/ と一致する bot を全部チェックする（記憶にある追加・除外も反映する）。各 bot の今の description を main の .bot/<name>/persona.md の全文と比べ、違いがあれば repo の未反映か bot 側の変化かを一言で。各 bot の main の routines/ のファイル一覧も書く。main にマージ済みで未反映の persona は揃えて読み返して確かめる。終わったら必ず結果を自分のチャット側に引き継ぐ。実行からは持ち主に何も送らない。チャット側で引き継ぎを受けたら、(a) main に routines/ がある bot ごとに、その bot の会話を ReadTranscript で読み、会話に残った routine の作成・更新・読み出しの記録から今の name、schedule、prompt を取り出して main の routines/ と比べる。main にない routine がその bot にあればそれも書く。マージ済みで未反映の routine はその bot に更新を頼み、返事で確かめる。(b) 前回以降の各 bot の会話を ReadTranscript で読み、持ち主が同じ指示を繰り返している、bot が anti-jobs を破っている、routine が失敗や空振りをしている、報告が冗長、といった実際のやりとりを根拠にした改善案だけを、その repo の .bot/ を直す PR として一案一本出す（マージしない。public repo には持ち主の名前やアカウント、他の repo、bot の id、マシン内のパスや内部の事情を書かない）。(c) 報告は bot ごとに一〜二行。ズレも案もない日は何も送らない。
