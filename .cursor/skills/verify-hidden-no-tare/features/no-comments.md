# no-comments

ESLint の flat config に `eslint-plugin-no-comments` を入れると、`//` と `/* */` のあるファイルは lint が落ち、コメントの無いファイルは通る。文字列の中の `//` と `/* */` はコメントではない。

## Sub-features

- `install-readme` は、README の `pnpm add -D` でプラグインを入れる。
- `lint-forbidden` は、コメントのあるファイルを、禁止のエラー文で落とす。
- `lint-clean` は、コメントの無いファイルを、終了コード 0 で通す。
- `lint-eslint10` は、同じプラグインに ESLint 10 を並べ、lint の落ち方と通り方を残す。

## How to get to it (user POV)

- プロジェクトで `pnpm add -D "github:RyoyaFukasawa/hidden-no-tare#path:/implants/no-comments"` を実行する。
- `eslint.config.mjs` に、プラグイン `no-comments` とルール `no-comments/no-comments` を書く。
- `eslint` に、コメントのあるファイルと、コメントの無いファイルを渡す。

## Driving it with shell

Preconditions:

- doctor が終了コード 0 である。
- サンプルは空で、hidden-no-tare の外にある。
- 導入元が readme のときは、上の `github:` の依存を使う。checkout のときは `git+file://$ROOT#path:/implants/no-comments` に替える。

- **パッケージを置く。** 空の `package.json` を書く。`{"name":"no-comments","private":true}` である。
- **README の設定を書く。** `eslint.config.mjs` は次である。

```js
import noComments from "eslint-plugin-no-comments";

export default [
  {
    plugins: {
      "no-comments": noComments,
    },
    rules: {
      "no-comments/no-comments": "error",
    },
  },
];
```

- **コメントのあるファイルを書く。** `src/commented.js` は `// 残った` と `/* 残った */` を含む。
- **コメントの無いファイルを書く。** `src/clean.js` は `const value = 1` と、文字列 `"// コメント"` と `"/* も */"` だけである。
- **導入する。** `pnpm add -D "github:RyoyaFukasawa/hidden-no-tare#path:/implants/no-comments"` を実行する。終了コードは 0 である。`pnpm list --depth 1` に `eslint-plugin-no-comments` が出る。
- **コメントを落とす。** `pnpm exec eslint src/commented.js` を実行する。終了コードは 0 以外である。標準出力または標準エラーに `コメントは禁止です。回避策を説明したくなったら、まず症状を再現して根本原因を直してください。` がある。
- **きれいなコードを通す。** `pnpm exec eslint src/clean.js` を実行する。終了コードは 0 である。同じエラー文は無い。
- **ESLint 10 を別の空ディレクトリで並べる。** 同じ `package.json`、設定、2ファイルを置き、`pnpm add -D "github:RyoyaFukasawa/hidden-no-tare#path:/implants/no-comments" eslint@10` を実行する。そのあと、同じ2つの `eslint` コマンドを実行する。落ち方と通り方は、上と同じである。
- **Proof.** 4コマンドそれぞれの command、stdout、stderr、exit を証拠に残す。peer の警告文も、導入の stderr に残っていればそのまま残す。

## Gotchas

- パッケージが CommonJS のときは、設定ファイル名は `eslint.config.mjs` である。`eslint.config.js` に `import` を書くと、設定を読む前に落ちる。
- コメント付きの失敗は、終了コード 0 以外であれば足りる。ESLint は 1 である。1 以外の 0 でない値を、成功の条件から外さない。
- 文字列の `//` はコメントではない。きれいなファイルからそれを消して通っても、文字列を許したことにはならない。
- peer は `eslint@^9.0.0` である。README の導入は ESLint 9 を peer として入れる。ESLint 10 を明示すると unmet peer になることがある。警告の有無では失敗にしない。lint の終了コードとエラー文で判定する。implant の `package.json` は変えない。
- pnpm はコミットを入れる。作業ツリーの未保存の編集は、導入結果に出ない。
