const defaultPatterns = [
  /^eslint-disable(?:-next-line|-line)?(?:\s|$)/,
  /^@ts-[\w-]+/,
  /^#__PURE__$/,
];

function compile(source) {
  try {
    return new RegExp(source);
  } catch {
    throw new Error(`allow の正規表現が不正です: ${source}`);
  }
}

function matches(pattern, text) {
  pattern.lastIndex = 0;
  return pattern.test(text);
}

export default {
  meta: {
    type: "problem",
    docs: {
      description: "コメントを禁止し、ツールへの指示だけを通す。",
    },
    schema: [
      {
        type: "object",
        additionalProperties: false,
        properties: {
          allow: {
            type: "array",
            items: { type: "string" },
          },
        },
      },
    ],
    messages: {
      forbidden:
        "コメントは禁止です。回避策を説明したくなったら、まず症状を再現して根本原因を直してください。",
    },
  },
  create(context) {
    const allow = context.options[0]?.allow ?? [];
    const patterns = defaultPatterns.concat(allow.map(compile));

    return {
      Program() {
        for (const comment of context.sourceCode.getAllComments()) {
          if (comment.type === "Shebang") {
            continue;
          }
          const text = comment.value.trim();
          if (patterns.some((pattern) => matches(pattern, text))) {
            continue;
          }
          context.report({
            loc: comment.loc,
            messageId: "forbidden",
          });
        }
      },
    };
  },
};
