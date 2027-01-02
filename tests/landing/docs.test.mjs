import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";

import {
  extractHeadingIds,
  extractInternalLinks,
  parseFrontmatter,
  validateDocs,
  validateNavigation,
} from "./docs_validator.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const LANDING_DIR = path.resolve(__dirname, "../../landing");
const DOCS_DIR = path.join(LANDING_DIR, "docs");
const PUBLIC_DIR = path.join(LANDING_DIR, "public");
const NAV_YAML_PATH = path.join(LANDING_DIR, "navigation.yaml");
const NAV_TS_PATH = path.join(LANDING_DIR, "lib/docs/navigation.ts");

function withTempWorkspace(setupFn, assertFn) {
  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), "tld-landing-test-"));
  try {
    setupFn(tmpDir);
    assertFn(tmpDir);
  } finally {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }
}

function writeFixtureFile(rootDir, relPath, content) {
  const fullPath = path.join(rootDir, relPath);
  fs.mkdirSync(path.dirname(fullPath), { recursive: true });
  fs.writeFileSync(fullPath, content, "utf8");
}

// =============================================================================
// Live repository checks (landing/docs & landing/navigation.yaml)
// =============================================================================

test("landing/docs: all markdown files have valid frontmatter and internal links", () => {
  const result = validateDocs({ docsDir: DOCS_DIR, publicDir: PUBLIC_DIR });
  assert.ok(result.docCount > 0, "expected at least one documentation file");
  assert.deepEqual(
    result.errors,
    [],
    `Found documentation validation errors:\n${result.errors.join("\n")}`
  );
});

test("landing/navigation.yaml: all entries are unique and resolve to existing docs", () => {
  const result = validateNavigation({
    docsDir: DOCS_DIR,
    navYamlPath: NAV_YAML_PATH,
  });
  assert.ok(result.sectionCount > 0, "expected at least one navigation section");
  assert.ok(result.itemCount > 0, "expected at least one navigation item");
  assert.deepEqual(
    result.errors,
    [],
    `Found navigation.yaml validation errors:\n${result.errors.join("\n")}`
  );
});

test("landing/lib/docs/navigation.ts: every configured file exists in landing/docs", () => {
  const source = fs.readFileSync(NAV_TS_PATH, "utf8");
  const fileMatches = [...source.matchAll(/file:\s*"([^"]+)"/g)].map((m) => m[1]);
  assert.ok(fileMatches.length > 0, "expected file entries in navigation.ts");

  const missing = fileMatches.filter(
    (relFile) => !fs.existsSync(path.join(DOCS_DIR, relFile))
  );
  assert.deepEqual(
    missing,
    [],
    `navigation.ts references missing doc files:\n${missing.join("\n")}`
  );
});

// =============================================================================
// Unit tests with isolated temp fixtures (edge cases & failure detection)
// =============================================================================

test("parseFrontmatter rejects missing, unclosed, and malformed frontmatter", () => {
  const missing = parseFrontmatter("# Just a heading\n\nNo frontmatter here.");
  assert.equal(missing.ok, false);
  assert.match(missing.error, /missing opening frontmatter/);

  const unclosed = parseFrontmatter("---\ntitle: Broken\ndescription: Oops\n# Body");
  assert.equal(unclosed.ok, false);
  assert.match(unclosed.error, /unclosed frontmatter/);

  const malformed = parseFrontmatter("---\ntitle: Ok\nnot_a_key_value_line\n---\nBody");
  assert.equal(malformed.ok, false);
  assert.match(malformed.error, /malformed frontmatter/);
});

test("validateDocs catches missing frontmatter fields, broken doc links, and bad anchors", () => {
  withTempWorkspace(
    (tmpDir) => {
      writeFixtureFile(
        tmpDir,
        "docs/intro/welcome.md",
        [
          "---",
          "title: Welcome",
          "description: Intro page",
          "section: Introduction",
          "---",
          "",
          "# Welcome",
          "",
          "## Getting Started",
          "",
          "Valid link: [Guide](/docs/intro/guide#setup)",
          "Broken doc link: [Missing](/docs/intro/does-not-exist)",
          "Broken anchor: [Bad Anchor](/docs/intro/guide#missing-heading)",
          "Broken self anchor: [Self](#non-existent)",
          "Broken relative link: [Rel](./missing.md)",
          "",
          "```markdown",
          "Code block link should be ignored: [Fake](/docs/should/ignore)",
          "```",
          "",
          "Inline code should be ignored: `[Inline](/docs/also/ignore)`",
        ].join("\n")
      );

      writeFixtureFile(
        tmpDir,
        "docs/intro/guide.md",
        [
          "---",
          "title: Guide",
          "section: Introduction",
          "---",
          "",
          "## Setup",
          "",
          "Valid relative link: [Back](./welcome.md#getting-started)",
        ].join("\n")
      );
    },
    (tmpDir) => {
      const result = validateDocs({ docsDir: path.join(tmpDir, "docs") });
      assert.equal(result.ok, false);

      const joined = result.errors.join("\n");
      assert.match(joined, /intro\/guide\.md: missing or empty frontmatter field "description"/);
      assert.match(joined, /broken internal doc link "\/docs\/intro\/does-not-exist"/);
      assert.match(joined, /broken anchor "#missing-heading" in "\/docs\/intro\/guide#missing-heading"/);
      assert.match(joined, /broken anchor "#non-existent"/);
      assert.match(joined, /broken relative link "\.\/missing\.md"/);
      assert.doesNotMatch(joined, /should\/ignore/);
      assert.doesNotMatch(joined, /also\/ignore/);
      assert.doesNotMatch(joined, /getting-started/);
    }
  );
});

test("validateNavigation catches missing files, duplicate slugs, and slug/file mismatches", () => {
  withTempWorkspace(
    (tmpDir) => {
      writeFixtureFile(
        tmpDir,
        "docs/intro/welcome.md",
        "---\ntitle: Welcome\ndescription: Hi\nsection: Intro\n---\n\nHello.\n"
      );

      writeFixtureFile(
        tmpDir,
        "navigation.yaml",
        [
          "sections:",
          "  - id: intro",
          "    title: Intro",
          "    items:",
          "      - title: Welcome",
          "        slug: intro/welcome",
          "        file: intro/welcome.md",
          "      - title: Duplicate Slug",
          "        slug: intro/welcome",
          "        file: intro/missing.md",
          "      - title: Mismatched Slug",
          "        slug: intro/wrong-slug",
          "        file: intro/welcome.md",
        ].join("\n")
      );
    },
    (tmpDir) => {
      const result = validateNavigation({
        docsDir: path.join(tmpDir, "docs"),
        navYamlPath: path.join(tmpDir, "navigation.yaml"),
      });
      assert.equal(result.ok, false);

      const joined = result.errors.join("\n");
      assert.match(joined, /duplicate navigation slug: "intro\/welcome"/);
      assert.match(joined, /points to missing file: intro\/missing\.md/);
      assert.match(joined, /navigation slug "intro\/wrong-slug" does not match file path "intro\/welcome\.md"/);
      assert.match(joined, /duplicate navigation file path: "intro\/welcome\.md"/);
    }
  );
});

test("extractHeadingIds and extractInternalLinks skip fenced code blocks", () => {
  const md = [
    "## Real Heading!",
    "",
    "```md",
    "## Fake Heading",
    "[Fake](/docs/fake)",
    "```",
    "",
    "See [Real](/docs/real) and [External](https://example.com).",
  ].join("\n");

  const headings = extractHeadingIds(md);
  assert.equal(headings.has("real-heading"), true);
  assert.equal(headings.has("fake-heading"), false);

  const links = extractInternalLinks(md);
  assert.equal(links.length, 1);
  assert.equal(links[0].target, "/docs/real");
});
