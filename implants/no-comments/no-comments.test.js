import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { Linter, RuleTester } from "eslint";
import plugin from "./index.js";
import rule from "./no-comments.js";

RuleTester.describe = describe;
RuleTester.it = it;
RuleTester.itOnly = it.only;

const message =
  "コメントは禁止です。回避策を説明したくなったら、まず症状を再現して根本原因を直してください。";

const tester = new RuleTester({
  languageOptions: {
    ecmaVersion: "latest",
    sourceType: "module",
  },
});

tester.run("no-comments", rule, {
  valid: [
    {
      name: "コメントが無い",
      code: "const value = 1;\n",
    },
    {
      name: "文字列はコメントではない",
      code: 'const text = "// コメント";\nconst block = "/* も */";\n',
    },
    {
      name: "テンプレートはコメントではない",
      code: "const text = `// コメント\n/* も */`;\n",
    },
    {
      name: "shebang だけ",
      code: "#!/usr/bin/env node\n",
    },
    {
      name: "shebang のあとのコード",
      code: "#!/usr/bin/env node\nconst value = 1;\n",
    },
    {
      name: "eslint-disable-next-line",
      code: "// eslint-disable-next-line no-console\nconsole.log(1);\n",
    },
    {
      name: "eslint-disable-line",
      code: "const value = 1; // eslint-disable-line no-magic-numbers\n",
    },
    {
      name: "行の eslint-disable",
      code: "// eslint-disable no-console\nconsole.log(1);\n",
    },
    {
      name: "ブロックの eslint-disable",
      code: "/* eslint-disable no-console */\nconsole.log(1);\n",
    },
    {
      name: "eslint-disable の説明は指示の一部",
      code: "/* eslint-disable no-console -- 入口 */\nconsole.log(1);\n",
    },
    {
      name: "区切りの直後の eslint-disable-line",
      code: "const value = 1; //eslint-disable-line no-magic-numbers\n",
    },
    {
      name: "ブロックの eslint-disable-next-line",
      code: "/* eslint-disable-next-line no-console */\nconsole.log(1);\n",
    },
    {
      name: "@ts-expect-error",
      code: "// @ts-expect-error\nconst value = 1;\n",
    },
    {
      name: "@ts-expect-error に説明が続く",
      code: "// @ts-expect-error 型定義が古い\nconst value = 1;\n",
    },
    {
      name: "@ts-ignore",
      code: "// @ts-ignore\nconst value = 1;\n",
    },
    {
      name: "ブロックの @ts-nocheck",
      code: "/* @ts-nocheck */\nconst value = 1;\n",
    },
    {
      name: "@ts-check",
      code: "// @ts-check\nconst value = 1;\n",
    },
    {
      name: "空白付きの #__PURE__",
      code: "const value = /* #__PURE__ */ create();\n",
    },
    {
      name: "空白なしの #__PURE__",
      code: "const value = /*#__PURE__*/ create();\n",
    },
    {
      name: "コメントの無い setTimeout",
      code: "setTimeout(retry, 0);\n",
    },
    {
      name: "足した許可と、既定の許可",
      code: "// @ts-ignore\n// prettier-ignore\nconst value = 1;\n",
      options: [{ allow: ["^prettier-ignore$"] }],
    },
  ],
  invalid: [
    {
      name: "行コメント",
      code: "// 残った\nconst value = 1;\n",
      errors: [{ messageId: "forbidden", line: 1 }],
    },
    {
      name: "ブロックコメント",
      code: "/* 残った */\nconst value = 1;\n",
      errors: [{ messageId: "forbidden" }],
    },
    {
      name: "JSDoc",
      code: "/**\n * @param {string} name\n */\nfunction greet(name) {\n  return name;\n}\n",
      errors: [{ messageId: "forbidden", line: 1 }],
    },
    {
      name: "行末コメント",
      code: "const value = 1; // 古い\n",
      errors: [{ messageId: "forbidden", line: 1 }],
    },
    {
      name: "TODO",
      code: "// TODO\nconst value = 1;\n",
      errors: [{ messageId: "forbidden" }],
    },
    {
      name: "文中の eslint-disable は指示ではない",
      code: "// ここは eslint-disable の説明ではない\nconst value = 1;\n",
      errors: [{ messageId: "forbidden" }],
    },
    {
      name: "@ の無い ts-expect-error",
      code: "// ts-expect-error\nconst value = 1;\n",
      errors: [{ messageId: "forbidden" }],
    },
    {
      name: "@ts- だけでは通さない",
      code: "// @ts-\nconst value = 1;\n",
      errors: [{ messageId: "forbidden" }],
    },
    {
      name: "#__PURE__ に余計な文字",
      code: "const value = /* #__PURE__ extra */ create();\n",
      errors: [{ messageId: "forbidden" }],
    },
    {
      name: "空のコメント",
      code: "//\nconst value = 1;\n",
      errors: [{ messageId: "forbidden" }],
    },
    {
      name: "global 指示は許可していない",
      code: "/* global value */\nconst value = 1;\n",
      errors: [{ messageId: "forbidden" }],
    },
    {
      name: "eslint-enable は既定では落とす",
      code: "// eslint-enable no-console\nconst value = 1;\n",
      errors: [{ messageId: "forbidden" }],
    },
    {
      name: "prettier-ignore は既定では落とす",
      code: "// prettier-ignore\nconst value = 1;\n",
      errors: [{ messageId: "forbidden" }],
    },
    {
      name: "足した許可は別のコメントまでは通さない",
      code: "// prettier-ignore\n// まだ説明\n",
      options: [{ allow: ["^prettier-ignore$"] }],
      errors: [{ messageId: "forbidden", line: 2 }],
    },
    {
      name: "回避策をコメントで正当化している",
      code: "// 描画が終わるまで待つ\nsetTimeout(() => {\n  element.focus();\n}, 0);\n",
      errors: [{ message, line: 1 }],
    },
    {
      name: "コメントは残った数だけ落ちる",
      code: "// 一つ\nconst value = 1;\n/* 二つ */\n",
      errors: [
        { messageId: "forbidden", line: 1 },
        { messageId: "forbidden", line: 3 },
      ],
    },
    {
      name: "shebang のうしろのコメントだけ落ちる",
      code: "#!/usr/bin/env node\n// 残った\nconst value = 1;\n",
      errors: [{ messageId: "forbidden", line: 2 }],
    },
    {
      name: "行コメントの shebang は通さない",
      code: "// #!/usr/bin/env node\n",
      errors: [{ messageId: "forbidden", line: 1 }],
    },
  ],
});

it("プラグインは no-comments ルールを返す", () => {
  assert.equal(plugin.rules["no-comments"], rule);
});

it("allow の正規表現が不正なら、その場で落とす", () => {
  const linter = new Linter({ configType: "flat" });
  assert.throws(
    () => {
      linter.verify("const value = 1;\n", [
        {
          plugins: {
            local: {
              rules: {
                "no-comments": rule,
              },
            },
          },
          languageOptions: {
            ecmaVersion: "latest",
            sourceType: "module",
          },
          rules: {
            "local/no-comments": ["error", { allow: ["("] }],
          },
        },
      ]);
    },
    /allow の正規表現が不正です/,
  );
});
