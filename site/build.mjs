import { cpSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { dirname, join, relative, sep } from "node:path";
import { fileURLToPath } from "node:url";
import { Marked } from "marked";

const SITE = dirname(fileURLToPath(import.meta.url));
const ROOT = dirname(SITE);
const OUT = join(SITE, "dist");
const SKIP = new Set([".git", ".bot", ".cursor", "site", "node_modules"]);
const SITE_NAME = "Hidden no Tare";

const collect = (dir) =>
  readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    if (SKIP.has(entry.name)) return [];
    const path = join(dir, entry.name);
    if (entry.isDirectory()) return collect(path);
    return entry.name.endsWith(".md") ? [path] : [];
  });

const toHtmlPath = (mdPath) => mdPath.replace(/(^|\/)README\.md$/, "$1index.html").replace(/\.md$/, ".html");

const slug = (text) =>
  text
    .trim()
    .toLowerCase()
    .replace(/[^\p{L}\p{M}\p{N}\p{Pc}\- ]/gu, "")
    .replace(/ /g, "-");

let headings = [];

const escapeHtml = (text) => text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");

const plain = (text) => text.replace(/`([^`]+)`/g, "$1").replace(/\[([^\]]+)\]\([^)]*\)/g, "$1").replace(/[*_]/g, "");

const isLocal = (href) => !/^[a-z]+:/i.test(href) && !href.startsWith("#") && !href.startsWith("/");

const rewriteHref = (href) => {
  if (!isLocal(href)) return href;
  const [path, hash] = href.split("#");
  const target = path.endsWith(".md") ? toHtmlPath(path) : path;
  return hash === undefined ? target : `${target}#${hash}`;
};

const marked = new Marked({
  gfm: true,
  walkTokens(token) {
    if (token.type === "link") token.href = rewriteHref(token.href);
  },
  renderer: {
    heading({ tokens, depth, text }) {
      const inner = this.parser.parseInline(tokens);
      const numbered = depth === 2 && inner.match(/^(\d+)\.\s+(.*)$/s);
      const body = numbered ? `<span class="num">${numbered[1]}</span>${numbered[2]}` : inner;
      if (depth === 2 || depth === 3) headings.push({ depth, id: slug(text), text: plain(text) });
      return `<h${depth} id="${slug(text)}">${body}</h${depth}>\n`;
    },
    paragraph({ tokens }) {
      const inner = this.parser.parseInline(tokens);
      const updated = inner.match(/^最終更新: (\d{4}-\d{2}-\d{2})$/);
      return updated ? `<p class="meta">最終更新 ${updated[1]}</p>\n` : `<p>${inner}</p>\n`;
    },
  },
});

const decorate = (html) =>
  html
    .replaceAll("<details>", '<details class="detail">')
    .replace(/<\/summary>/g, '</summary>\n<div class="detail-body">')
    .replaceAll("</details>", "</div>\n</details>");

const tocItem = ({ depth, id, text }) => {
  const numbered = depth === 2 && text.match(/^(\d+)\.\s+(.*)$/);
  const label = numbered ? `<span class="num">${numbered[1]}</span>${escapeHtml(numbered[2])}` : escapeHtml(text);
  return `<li class="toc-${depth}"><a href="#${id}">${label}</a></li>`;
};

const toc = (items) =>
  items.length < 2
    ? ""
    : `<aside class="toc" aria-label="目次"><nav><p class="toc-title">目次</p><ol>${items.map(tocItem).join("")}</ol></nav></aside>\n`;

const page = ({ title, body, toRoot, side }) => `<!doctype html>
<html lang="ja">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${title === SITE_NAME ? title : `${title} | ${SITE_NAME}`}</title>
<link rel="stylesheet" href="${toRoot}style.css">
</head>
<body${side ? ' class="has-toc"' : ""}>
<header class="site-header"><div class="wrap"><a class="site-name" href="${toRoot}index.html">${SITE_NAME}</a></div></header>
<main><div class="wrap">
<article class="content">
${body}</article>
${side}</div></main>
<footer class="site-footer"><div class="wrap"><a href="${toRoot}index.html">一覧に戻る</a></div></footer>
${side ? `<script src="${toRoot}toc.js" defer></script>\n` : ""}</body>
</html>
`;

rmSync(OUT, { recursive: true, force: true });

for (const file of collect(ROOT)) {
  const rel = relative(ROOT, file).split(sep).join("/");
  const source = readFileSync(file, "utf8");
  const title = source.match(/^#\s+(.+)$/m)?.[1].trim() ?? SITE_NAME;
  const out = join(OUT, toHtmlPath(rel));
  const depth = rel.split("/").length - 1;
  mkdirSync(dirname(out), { recursive: true });
  headings = [];
  const body = decorate(marked.parse(source));
  writeFileSync(out, page({ title, body, toRoot: "../".repeat(depth), side: rel.endsWith("README.md") && depth === 0 ? "" : toc(headings) }));
}

cpSync(join(SITE, "style.css"), join(OUT, "style.css"));
cpSync(join(SITE, "toc.js"), join(OUT, "toc.js"));
