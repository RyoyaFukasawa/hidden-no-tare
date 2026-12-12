# .bot

この repo を担当する Grok Bot（Hidden no Doorman、Hidden no Builder、Hidden no Cleaner）と、bot の管理係 Hidden no Fixer の設定の正本。

- `<bot>/persona.md`: bot の description。
- `<bot>/routines/*.md`: routine の name、schedule、timing、deliverTo と prompt 全文。

命名: 全体の入口は「<Project> Doorman」、記事の追加や編集は「<Project> Builder」、メンテ役は「<Project> Cleaner」、管理役（bot の設定を main と比べて直す役）は「<Project> Fixer」。

フォルダ名: bot の名前を小文字にし、空白をハイフンに替える。表示名はそのまま残す。

- `hidden-no-doorman`: Hidden no Doorman。全体の入口。
- `hidden-no-builder`: Hidden no Builder。記事の追加や編集。
- `hidden-no-cleaner`: Hidden no Cleaner。週次メンテ。
- `hidden-no-fixer`: Hidden no Fixer。bot の設定を main と比べて直す。

main に入った内容を実際の bot に反映するのは Hidden no Fixer。記憶や接続の秘密は置かない。
