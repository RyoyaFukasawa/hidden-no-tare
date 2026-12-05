import rule from "./no-comments.js";

const plugin = {
  meta: {
    name: "eslint-plugin-no-comments",
  },
  rules: {
    "no-comments": rule,
  },
};

export default plugin;
