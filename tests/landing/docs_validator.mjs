import fs from "node:fs";
import path from "node:path";

export const REQUIRED_FRONTMATTER_FIELDS = ["title", "description", "section"];

/**
 * Mirrors landing/lib/docs/toc.ts slugifyHeading so anchor checks stay aligned
 * with the rendered documentation TOC and heading IDs.
 */
export function slugifyHeading(text) {
  return text
    .toLowerCase()
    .replace(/[^\w\s-]/g, "")
    .trim()
    .replace(/\s+/g, "-");
}

/**
 * Recursively collects all .md and .mdx files under docsDir, sorted POSIX-style.
 */
export function collectDocFiles(docsDir) {
  const results = [];

  function walk(currentDir) {
    for (const entry of fs.readdirSync(currentDir, { withFileTypes: true })) {
      const fullPath = path.join(currentDir, entry.name);
      if (entry.isDirectory()) {
        walk(fullPath);
      } else if (entry.isFile() && /\.(md|mdx)$/.test(entry.name)) {
        const rel = path.relative(docsDir, fullPath).split(path.sep).join("/");
        results.push(rel);
      }
    }
  }

  if (fs.existsSync(docsDir)) {
    walk(docsDir);
  }
  return results.sort();
}

/**
 * Parses and validates YAML frontmatter at the top of a markdown document.
 */
export function parseFrontmatter(fileContent) {
  if (!fileContent.startsWith("---\n") && !fileContent.startsWith("---\r\n")) {
    return {
      ok: false,
      error: "missing opening frontmatter delimiter (---)",
      frontmatter: {},
      content: fileContent,
    };
  }

  const match = fileContent.match(/^---\r?\n([\s\S]*?)\r?\n---(?:\r?\n|$)([\s\S]*)$/);
  if (!match) {
    return {
      ok: false,
      error: "unclosed frontmatter block (missing closing ---)",
      frontmatter: {},
      content: "",
    };
  }

  const yamlBlock = match[1];
  const content = match[2];
  const frontmatter = {};

  for (const rawLine of yamlBlock.split(/\r?\n/)) {
    const trimmed = rawLine.trim();
    if (!trimmed || trimmed.startsWith("#")) continue;

    const colonIdx = trimmed.indexOf(":");
    if (colonIdx === -1) {
      return {
        ok: false,
        error: `malformed frontmatter line: "${trimmed}"`,
        frontmatter,
        content,
      };
    }

    const key = trimmed.slice(0, colonIdx).trim();
    let value = trimmed.slice(colonIdx + 1).trim();
    if (
      (value.startsWith('"') && value.endsWith('"')) ||
      (value.startsWith("'") && value.endsWith("'"))
    ) {
      value = value.slice(1, -1).trim();
    }
    frontmatter[key] = value;
  }

  return { ok: true, error: null, frontmatter, content };
}

/**
 * Extracts heading anchor IDs (H1-H4) from markdown, skipping fenced code blocks.
 */
export function extractHeadingIds(markdown) {
  const ids = new Set();
  const lines = markdown.split(/\r?\n/);
  let inCodeBlock = false;

  for (const line of lines) {
    const trimmed = line.trim();
    if (trimmed.startsWith("```")) {
      inCodeBlock = !inCodeBlock;
      continue;
    }
    if (inCodeBlock) continue;

    const headingMatch = trimmed.match(/^#{1,4}\s+(.+)$/);
    if (headingMatch) {
      const headingText = headingMatch[1].trim();
      const id = slugifyHeading(headingText);
      if (id) ids.add(id);
    }
  }

  return ids;
}

/**
 * Extracts internal markdown links and images outside fenced code blocks and inline code.
 */
export function extractInternalLinks(markdown) {
  const links = [];
  const lines = markdown.split(/\r?\n/);
  let inCodeBlock = false;

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const trimmed = line.trim();
    if (trimmed.startsWith("```")) {
      inCodeBlock = !inCodeBlock;
      continue;
    }
    if (inCodeBlock) continue;

    // Strip inline code spans so examples like `[label](/docs/foo)` aren't treated as live links.
    const withoutInlineCode = line.replace(/`[^`]*`/g, "");
    const regex = /(!?)\[([^\]]*)\]\(([^)]+)\)/g;
    let match;
    while ((match = regex.exec(withoutInlineCode)) !== null) {
      const isImage = match[1] === "!";
      // Strip optional markdown link title: (url "title")
      const rawTarget = match[3].trim().split(/\s+/)[0];
      if (!rawTarget) continue;

      if (/^(https?:|mailto:|tel:)/i.test(rawTarget)) {
        continue;
      }

      links.push({
        line: i + 1,
        isImage,
        target: rawTarget,
      });
    }
  }

  return links;
}

/**
 * Parses landing/navigation.yaml into sections and items without external YAML dependencies.
 */
export function parseNavigationYaml(yamlContent) {
  const sections = [];
  let currentSection = null;
  let currentItem = null;
  let inItems = false;

  const stripQuotes = (val) => {
    const trimmed = val.trim();
    if (
      (trimmed.startsWith('"') && trimmed.endsWith('"')) ||
      (trimmed.startsWith("'") && trimmed.endsWith("'"))
    ) {
      return trimmed.slice(1, -1);
    }
    return trimmed;
  };

  for (const rawLine of yamlContent.split(/\r?\n/)) {
    if (!rawLine.trim() || rawLine.trim().startsWith("#")) continue;
    if (rawLine.trim() === "sections:") continue;

    // Section start: "  - id: introduction"
    const sectionStart = rawLine.match(/^  -\s+(\w+):\s*(.*)$/);
    if (sectionStart) {
      currentSection = { items: [] };
      currentSection[sectionStart[1]] = stripQuotes(sectionStart[2]);
      sections.push(currentSection);
      currentItem = null;
      inItems = false;
      continue;
    }

    // Section property: "    title: Introduction" or "    items:"
    const sectionProp = rawLine.match(/^    (\w+):\s*(.*)$/);
    if (sectionProp && currentSection) {
      if (sectionProp[1] === "items") {
        inItems = true;
      } else {
        currentSection[sectionProp[1]] = stripQuotes(sectionProp[2]);
      }
      continue;
    }

    // Item start: "      - title: Welcome"
    const itemStart = rawLine.match(/^      -\s+(\w+):\s*(.*)$/);
    if (itemStart && currentSection && inItems) {
      currentItem = {};
      currentItem[itemStart[1]] = stripQuotes(itemStart[2]);
      currentSection.items.push(currentItem);
      continue;
    }

    // Item property: "        slug: introduction/welcome"
    const itemProp = rawLine.match(/^        (\w+):\s*(.*)$/);
    if (itemProp && currentItem) {
      currentItem[itemProp[1]] = stripQuotes(itemProp[2]);
    }
  }

  return sections;
}

/**
 * Validates navigation.yaml entries against the docs directory.
 */
export function validateNavigation({ docsDir, navYamlPath }) {
  const errors = [];

  if (!fs.existsSync(navYamlPath)) {
    return {
      ok: false,
      sectionCount: 0,
      itemCount: 0,
      errors: [`navigation file not found: ${navYamlPath}`],
    };
  }

  const yamlContent = fs.readFileSync(navYamlPath, "utf8");
  const sections = parseNavigationYaml(yamlContent);

  if (sections.length === 0) {
    errors.push("navigation.yaml contains no sections");
  }

  const seenSectionIds = new Set();
  const seenSlugs = new Set();
  const seenFiles = new Set();
  let itemCount = 0;
  const resolvedDocsDir = path.resolve(docsDir);

  for (const section of sections) {
    if (!section.id) {
      errors.push("navigation section is missing an id");
    } else if (seenSectionIds.has(section.id)) {
      errors.push(`duplicate navigation section id: "${section.id}"`);
    } else {
      seenSectionIds.add(section.id);
    }

    if (!section.title) {
      errors.push(`navigation section "${section.id || "(unknown)"}" is missing a title`);
    }

    for (const item of section.items) {
      itemCount += 1;
      const label = item.slug || item.file || item.title || `section:${section.id}`;

      if (!item.title) {
        errors.push(`navigation item "${label}" is missing a title`);
      }
      if (!item.slug) {
        errors.push(`navigation item "${label}" is missing a slug`);
      }
      if (!item.file) {
        errors.push(`navigation item "${label}" is missing a file path`);
        continue;
      }

      if (item.slug) {
        if (seenSlugs.has(item.slug)) {
          errors.push(`duplicate navigation slug: "${item.slug}"`);
        }
        seenSlugs.add(item.slug);
      }

      if (seenFiles.has(item.file)) {
        errors.push(`duplicate navigation file path: "${item.file}"`);
      }
      seenFiles.add(item.file);

      const expectedSlug = item.file.replace(/\.(md|mdx)$/, "");
      if (item.slug && item.slug !== expectedSlug) {
        errors.push(
          `navigation slug "${item.slug}" does not match file path "${item.file}" (expected "${expectedSlug}")`
        );
      }

      const resolvedFile = path.resolve(resolvedDocsDir, item.file);
      if (
        !resolvedFile.startsWith(resolvedDocsDir + path.sep) ||
        !fs.existsSync(resolvedFile) ||
        !fs.statSync(resolvedFile).isFile()
      ) {
        errors.push(`navigation item "${label}" points to missing file: ${item.file}`);
      }
    }
  }

  return {
    ok: errors.length === 0,
    sectionCount: sections.length,
    itemCount,
    errors,
  };
}

/**
 * Validates markdown frontmatter and internal links across all docs in docsDir.
 */
export function validateDocs({ docsDir, publicDir = null }) {
  const errors = [];
  const docFiles = collectDocFiles(docsDir);

  if (docFiles.length === 0) {
    return {
      ok: false,
      docCount: 0,
      linkCount: 0,
      errors: [`no markdown documentation files found under ${docsDir}`],
    };
  }

  // First pass: parse frontmatter and collect heading IDs for every doc slug.
  const docsBySlug = new Map();
  const parsedDocs = [];

  for (const relPath of docFiles) {
    const fullPath = path.join(docsDir, relPath);
    const raw = fs.readFileSync(fullPath, "utf8");
    const parsed = parseFrontmatter(raw);

    if (!parsed.ok) {
      errors.push(`${relPath}: ${parsed.error}`);
    } else {
      for (const field of REQUIRED_FRONTMATTER_FIELDS) {
        if (!parsed.frontmatter[field] || !parsed.frontmatter[field].trim()) {
          errors.push(`${relPath}: missing or empty frontmatter field "${field}"`);
        }
      }
      if (!parsed.content.trim()) {
        errors.push(`${relPath}: document body is empty`);
      }
    }

    const slug = relPath.replace(/\.(md|mdx)$/, "");
    const headingIds = extractHeadingIds(parsed.content || raw);
    const entry = { relPath, slug, content: parsed.content || raw, headingIds };
    docsBySlug.set(slug, entry);
    parsedDocs.push(entry);
  }

  // Second pass: validate all internal links and optional heading anchors.
  let linkCount = 0;
  const resolvedDocsDir = path.resolve(docsDir);
  const resolvedPublicDir = publicDir ? path.resolve(publicDir) : null;

  for (const doc of parsedDocs) {
    const links = extractInternalLinks(doc.content);
    for (const link of links) {
      linkCount += 1;
      const { line, target, isImage } = link;

      // Reject dangerous protocols even in doc markdown.
      if (/^(javascript:|data:|vbscript:|\/\/)/i.test(target)) {
        errors.push(`${doc.relPath}:${line}: unsafe link target "${target}"`);
        continue;
      }

      const hashIdx = target.indexOf("#");
      const targetPath = hashIdx === -1 ? target : target.slice(0, hashIdx);
      const anchor = hashIdx === -1 ? "" : target.slice(hashIdx + 1);

      // Same-file anchor link: #some-heading
      if (!targetPath && anchor) {
        if (!doc.headingIds.has(anchor)) {
          errors.push(`${doc.relPath}:${line}: broken anchor "#${anchor}"`);
        }
        continue;
      }

      // Root-relative links starting with "/"
      if (targetPath.startsWith("/")) {
        if (targetPath === "/" || targetPath === "/docs" || targetPath === "/docs/") {
          continue;
        }

        if (targetPath.startsWith("/docs/")) {
          const targetSlug = targetPath
            .replace(/^\/docs\//, "")
            .replace(/\/$/, "")
            .replace(/\.(md|mdx)$/, "");
          const targetDoc = docsBySlug.get(targetSlug);

          if (!targetDoc) {
            // Allow static images under public/docs/... if present
            if (isImage && resolvedPublicDir) {
              const assetPath = path.resolve(resolvedPublicDir, targetPath.slice(1));
              if (
                assetPath.startsWith(resolvedPublicDir + path.sep) &&
                fs.existsSync(assetPath) &&
                fs.statSync(assetPath).isFile()
              ) {
                continue;
              }
            }
            errors.push(`${doc.relPath}:${line}: broken internal doc link "${target}"`);
            continue;
          }

          if (anchor && !targetDoc.headingIds.has(anchor)) {
            errors.push(
              `${doc.relPath}:${line}: broken anchor "#${anchor}" in "${target}"`
            );
          }
          continue;
        }

        // Static assets in landing/public/ (e.g. /logo.png, /install.sh)
        if (resolvedPublicDir) {
          const assetPath = path.resolve(resolvedPublicDir, targetPath.slice(1));
          if (
            assetPath.startsWith(resolvedPublicDir + path.sep) &&
            fs.existsSync(assetPath) &&
            fs.statSync(assetPath).isFile()
          ) {
            continue;
          }
        }

        errors.push(`${doc.relPath}:${line}: unresolved root link "${target}"`);
        continue;
      }

      // Relative path from the current document's directory
      const currentDir = path.dirname(path.join(resolvedDocsDir, doc.relPath));
      const cleanRel = targetPath.replace(/\/$/, "");
      const candidates = [
        path.resolve(currentDir, cleanRel),
        path.resolve(currentDir, `${cleanRel}.md`),
        path.resolve(currentDir, `${cleanRel}.mdx`),
      ];

      const matchedPath = candidates.find(
        (candidate) =>
          candidate.startsWith(resolvedDocsDir + path.sep) &&
          fs.existsSync(candidate) &&
          fs.statSync(candidate).isFile()
      );

      if (!matchedPath) {
        errors.push(`${doc.relPath}:${line}: broken relative link "${target}"`);
        continue;
      }

      if (anchor) {
        const matchedRel = path
          .relative(resolvedDocsDir, matchedPath)
          .split(path.sep)
          .join("/");
        const matchedSlug = matchedRel.replace(/\.(md|mdx)$/, "");
        const targetDoc = docsBySlug.get(matchedSlug);
        if (targetDoc && !targetDoc.headingIds.has(anchor)) {
          errors.push(
            `${doc.relPath}:${line}: broken anchor "#${anchor}" in "${target}"`
          );
        }
      }
    }
  }

  return {
    ok: errors.length === 0,
    docCount: docFiles.length,
    linkCount,
    errors,
  };
}
