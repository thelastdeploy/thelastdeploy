const CONTROL_CHAR_REGEX = /[\u0000-\u001f\u007f]/;
const PROTOCOL_RELATIVE_OR_BACKSLASH_REGEX = /^(?:\/\/|\/\\|\\)/;
const SCHEME_PREFIX_REGEX = /^([^/?#]+):/;

export interface SanitizeUrlOptions {
  allowMailto?: boolean;
}

/**
 * Validate and sanitize a markdown link or media URL.
 * Allows safe relative/fragment references and http/https (plus optional mailto) URLs;
 * returns null for dangerous schemes (javascript:, data:, vbscript:, etc.) or malformed input.
 */
export function sanitizeMarkdownUrl(
  rawUrl: unknown,
  options: SanitizeUrlOptions = {}
): string | null {
  if (typeof rawUrl !== "string") return null;

  const trimmed = rawUrl.trim();
  if (!trimmed) return null;
  if (CONTROL_CHAR_REGEX.test(trimmed)) return null;
  if (/[<>]/.test(trimmed)) return null;
  if (PROTOCOL_RELATIVE_OR_BACKSLASH_REGEX.test(trimmed)) return null;

  if (trimmed.startsWith("#")) {
    return trimmed;
  }

  if (trimmed.startsWith("/") || trimmed.startsWith("./") || trimmed.startsWith("../")) {
    try {
      const resolved = new URL(trimmed, "https://tld.invalid");
      if (resolved.origin !== "https://tld.invalid") return null;
      return trimmed;
    } catch {
      return null;
    }
  }

  const schemeMatch = SCHEME_PREFIX_REGEX.exec(trimmed);
  if (schemeMatch) {
    const scheme = schemeMatch[1].toLowerCase();
    if (scheme === "http" || scheme === "https") {
      try {
        const parsed = new URL(trimmed);
        if (parsed.protocol !== `${scheme}:`) return null;
        return trimmed;
      } catch {
        return null;
      }
    }
    if (scheme === "mailto" && options.allowMailto !== false) {
      const recipient = trimmed.slice("mailto:".length).trim();
      return recipient.length > 0 ? trimmed : null;
    }
    return null;
  }

  // Relative path without leading dot/slash (e.g. "docs/guide.md#setup").
  return trimmed;
}

/** Return true when a sanitized URL targets an external http(s) origin. */
export function isExternalHttpUrl(safeUrl: string): boolean {
  return /^https?:\/\//i.test(safeUrl);
}
