import assert from "node:assert/strict";
import fs from "node:fs";
import Module, { createRequire } from "node:module";
import path from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const LANDING_DIR = path.resolve(__dirname, "../../landing");
const landingRequire = createRequire(path.join(LANDING_DIR, "package.json"));

const ts = landingRequire("typescript");
const React = landingRequire("react");
const { renderToStaticMarkup } = landingRequire("react-dom/server");

function resolveLocalTs(specifier, fromFile) {
  const base = specifier.startsWith("@/")
    ? path.join(LANDING_DIR, specifier.slice(2))
    : path.resolve(path.dirname(fromFile), specifier);
  const candidates = [
    base,
    `${base}.ts`,
    `${base}.tsx`,
    path.join(base, "index.ts"),
    path.join(base, "index.tsx"),
  ];
  for (const candidate of candidates) {
    if (fs.existsSync(candidate) && fs.statSync(candidate).isFile()) {
      return candidate;
    }
  }
  return null;
}

const moduleCache = new Map();

function loadLandingModule(entryPath) {
  const resolved = path.resolve(entryPath);
  if (moduleCache.has(resolved)) return moduleCache.get(resolved).exports;

  const source = fs.readFileSync(resolved, "utf8");
  const { outputText } = ts.transpileModule(source, {
    fileName: resolved,
    compilerOptions: {
      module: ts.ModuleKind.CommonJS,
      target: ts.ScriptTarget.ES2020,
      jsx: ts.JsxEmit.ReactJSX,
      esModuleInterop: true,
    },
  });

  const mod = new Module(resolved);
  moduleCache.set(resolved, mod);
  mod.require = (specifier) => {
    if (specifier.startsWith("@/") || specifier.startsWith("./") || specifier.startsWith("../")) {
      const target = resolveLocalTs(specifier, resolved);
      if (target) return loadLandingModule(target);
    }
    return landingRequire(specifier);
  };
  mod._compile(outputText, resolved);
  return mod.exports;
}

const { sanitizeMarkdownUrl } = loadLandingModule(
  path.join(LANDING_DIR, "lib/docs/safe-url.ts")
);
const { renderMarkdown } = loadLandingModule(
  path.join(LANDING_DIR, "lib/docs/markdown.tsx")
);

test("landing safe-url rejects dangerous URIs and preserves docs links", () => {
  assert.equal(sanitizeMarkdownUrl("javascript:alert(1)"), null);
  assert.equal(sanitizeMarkdownUrl("data:text/html,<script>alert(1)</script>"), null);
  assert.equal(sanitizeMarkdownUrl("vbscript:msgbox(1)"), null);
  assert.equal(sanitizeMarkdownUrl("//evil.example/a"), null);
  assert.equal(sanitizeMarkdownUrl("/docs/cli/configuration"), "/docs/cli/configuration");
  assert.equal(sanitizeMarkdownUrl("https://github.com/thelastdeploy/thelastdeploy"), "https://github.com/thelastdeploy/thelastdeploy");
});

test("renderMarkdown neutralizes XSS links, image links, and raw HTML across blocks", () => {
  const md = [
    "## [Heading link](javascript:alert(1))",
    "",
    "Paragraph [click](javascript:alert(2)) and [data](data:text/html,<script>1</script>) and [proto](//evil.example/x)",
    "",
    "- List ![bad img](javascript:alert(3))",
    "",
    "> Quote [vb](vbscript:1)",
    "",
    "| Col |",
    "| --- |",
    "| [cell](javascript:alert(4)) |",
    "",
    "<script>alert(5)</script>",
    "",
    "<img src=x onerror=alert(6)>",
  ].join("\n");

  const html = renderToStaticMarkup(renderMarkdown(md));

  assert.doesNotMatch(html, /javascript:/i);
  assert.doesNotMatch(html, /data:text\/html/i);
  assert.doesNotMatch(html, /vbscript:/i);
  assert.doesNotMatch(html, /href="\/\/evil\.example/i);
  assert.doesNotMatch(html, /<a\b/i);
  assert.doesNotMatch(html, /<img\b/i);
  assert.doesNotMatch(html, /<script\b/i);
  assert.match(html, /Heading link/);
  assert.match(html, /bad img/);
  assert.match(html, /&lt;script&gt;alert\(5\)&lt;\/script&gt;/);
});

test("renderMarkdown renders safe relative and external links properly", () => {
  const md = [
    "See [CLI Config](/docs/cli/configuration) or [GitHub](https://github.com/thelastdeploy/thelastdeploy).",
    "",
    "![Arch](/docs/arch.png)",
  ].join("\n");

  const html = renderToStaticMarkup(renderMarkdown(md));

  assert.match(html, /<a href="\/docs\/cli\/configuration">CLI Config<\/a>/);
  assert.match(html, /<a href="https:\/\/github\.com\/thelastdeploy\/thelastdeploy" target="_blank" rel="noopener noreferrer">GitHub<\/a>/);
  assert.match(html, /<img src="\/docs\/arch\.png" alt="Arch"\/>/);
});
