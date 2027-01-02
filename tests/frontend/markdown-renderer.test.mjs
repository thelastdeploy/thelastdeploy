import assert from "node:assert/strict";
import fs from "node:fs";
import Module, { createRequire } from "node:module";
import path from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const FRONTEND_DIR = path.resolve(__dirname, "../../web/frontend");
const frontendRequire = createRequire(path.join(FRONTEND_DIR, "package.json"));

const ts = frontendRequire("typescript");
const React = frontendRequire("react");
const { renderToStaticMarkup } = frontendRequire("react-dom/server");

function resolveLocalTs(specifier, fromFile) {
  const base = specifier.startsWith("@/")
    ? path.join(FRONTEND_DIR, specifier.slice(2))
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

function loadFrontendModule(entryPath) {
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
  const localRequire = (specifier) => {
    if (specifier.startsWith("@/") || specifier.startsWith("./") || specifier.startsWith("../")) {
      const target = resolveLocalTs(specifier, resolved);
      if (target) return loadFrontendModule(target);
    }
    return frontendRequire(specifier);
  };
  mod.require = localRequire;
  mod._compile(outputText, resolved);
  return mod.exports;
}

const { sanitizeMarkdownUrl, isExternalHttpUrl } = loadFrontendModule(
  path.join(FRONTEND_DIR, "lib/safe-url.ts")
);
const { MarkdownRenderer } = loadFrontendModule(
  path.join(FRONTEND_DIR, "components/shared/markdown-renderer.tsx")
);

test("sanitizeMarkdownUrl blocks dangerous schemes and malformed URLs", () => {
  const malicious = [
    "javascript:alert(1)",
    "  JaVaScRiPt:alert(1)",
    "java\tscript:alert(1)",
    "java\nscript:alert(1)",
    "data:text/html,<script>alert(1)</script>",
    "data:image/svg+xml,<svg onload=alert(1)>",
    "vbscript:msgbox(1)",
    "file:///etc/passwd",
    "blob:https://example.com/123",
    "//evil.example/phish",
    "/\\evil.example/phish",
    "\\evil.example\\share",
    "<javascript:alert(1)>",
    "mailto:",
    "mailto:   ",
    "https://",
    "",
    "   ",
    null,
    undefined,
  ];
  for (const input of malicious) {
    assert.equal(sanitizeMarkdownUrl(input), null, `Expected null for ${String(input)}`);
  }
  assert.equal(sanitizeMarkdownUrl("mailto:support@thelastdeploy.com", { allowMailto: false }), null);
});

test("sanitizeMarkdownUrl preserves safe relative and web URLs", () => {
  const safe = [
    "/modules/linux-101",
    "./lab.md",
    "../overview",
    "#setup",
    "docs/guide.md#step:1",
    "https://thelastdeploy.com/docs?q=1#top",
    "http://localhost:9000/modules",
    "mailto:help@thelastdeploy.com",
  ];
  for (const input of safe) {
    assert.equal(sanitizeMarkdownUrl(input), input);
  }
  assert.equal(isExternalHttpUrl("https://thelastdeploy.com"), true);
  assert.equal(isExternalHttpUrl("/modules/1"), false);
});

test("MarkdownRenderer neutralizes unsafe links, images, and raw HTML payloads", () => {
  const payload = [
    "[js link](javascript:alert(1))",
    "[mixed case](  JaVaScRiPt:alert(2))",
    "[entity](javascript&#58;alert(11))",
    "[data link](data:text/html,<script>alert(3)</script>)",
    "[vb link](vbscript:msgbox(4))",
    "[proto rel](//evil.example/login)",
    "![bad img](javascript:alert(5))",
    "![svg data](data:image/svg+xml;base64,PHN2Zz4=)",
    "<script>alert(7)</script>",
    "<img src=x onerror=alert(8)>",
    '<a href="javascript:alert(9)">raw</a>',
    "",
    "```bash",
    "<img src=x onerror=alert(10)>",
    "```",
  ].join("\n\n");

  const html = renderToStaticMarkup(React.createElement(MarkdownRenderer, { content: payload }));

  assert.doesNotMatch(html, /\bhref="/i);
  assert.doesNotMatch(html, /<a\b/i);
  assert.doesNotMatch(html, /<img\b/i);
  assert.doesNotMatch(html, /<script\b/i);
  assert.match(html, /js link/);
  assert.match(html, /mixed case/);
  assert.match(html, /entity/);
  assert.match(html, /&lt;script&gt;alert\(7\)&lt;\/script&gt;/);
  assert.match(html, /&lt;a href=&quot;javascript:alert\(9\)&quot;&gt;raw&lt;\/a&gt;/);
  assert.match(html, /&lt;img src=x onerror=alert\(10\)&gt;/);
});

test("MarkdownRenderer preserves safe internal and external links and images", () => {
  const content = [
    "[Local doc](/docs/cli#login)",
    "[External](https://thelastdeploy.com/guide)",
    "[Contact](mailto:team@thelastdeploy.com)",
    "![Diagram](https://thelastdeploy.com/diagram.png)",
  ].join("\n\n");

  const html = renderToStaticMarkup(React.createElement(MarkdownRenderer, { content }));

  assert.match(html, /<a href="\/docs\/cli#login">Local doc<\/a>/);
  assert.match(html, /<a href="https:\/\/thelastdeploy\.com\/guide" target="_blank" rel="noopener noreferrer">External<\/a>/);
  assert.match(html, /<a href="mailto:team@thelastdeploy\.com">Contact<\/a>/);
  assert.match(html, /<img src="https:\/\/thelastdeploy\.com\/diagram\.png" alt="Diagram"\/>/);
});
