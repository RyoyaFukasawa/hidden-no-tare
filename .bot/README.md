# .bot

この repo を担当する Grok Bot（Hidden no Cleaner、Hidden no Doorman）と、bot の管理係 Hidden no Fixer の設定の正本。

- `<bot>/persona.md`: bot の description。
- `<bot>/routines/*.md`: routine の name、schedule、timing、deliverTo と prompt 全文。

命名: 入口役は「<Project> Doorman」、メンテ役は「<Project> Cleaner」、管理役（bot の設定を main と比べて直す役）は「<Project> Fixer」。

フォルダ名: bot の名前を小文字にし、空白をハイフンに替える。表示名はそのまま残す。例: フォルダ `hidden-no-fixer` は bot「Hidden no Fixer」。

main に入った内容を実際の bot に反映するのは Hidden no Fixer。記憶や接続の秘密は置かない。
