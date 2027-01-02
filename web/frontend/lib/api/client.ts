import type { ModuleDetail, User } from "../types";
import { writeCache } from "../dashboard/use-dashboard-cache";

export function getApiBaseUrl(): string {
  const envUrl = process.env.NEXT_PUBLIC_API_URL;
  if (envUrl && envUrl.startsWith("http") && !envUrl.includes("app.thelastdeploy.com")) {
    return envUrl.replace(/\/$/, "");
  }
  if (typeof window !== "undefined") {
    const host = window.location.hostname;
    if (host === "localhost" || host.endsWith(".localhost") || host === "127.0.0.1") {
      return "http://localhost:9001";
    }
  }
  return "https://api.thelastdeploy.com";
}

function getCookieDomain(): string {
  if (typeof window === "undefined") return "";
  const host = window.location.hostname;
  if (host === "localhost" || host.endsWith(".localhost")) return "; domain=.localhost";
  if (host.endsWith(".thelastdeploy.com")) return "; domain=.thelastdeploy.com";
  return "";
}

function consumeAuthHash(): { token: string | null; org: string | null } {
  if (typeof window === "undefined" || !window.location.hash) {
    return { token: null, org: null };
  }
  if (!window.location.hash.includes("tld_auth=") && !window.location.hash.includes("tld_org=")) {
    return { token: null, org: null };
  }
  const params = new URLSearchParams(window.location.hash.slice(1));
  const handoffToken = params.get("tld_auth");
  const handoffOrg = params.get("tld_org");
  if (handoffToken) setToken(handoffToken);
  if (handoffOrg) {
    const prev = localStorage.getItem("selected_org");
    localStorage.setItem("selected_org", handoffOrg);
    if (prev && prev !== handoffOrg) {
      localStorage.removeItem("tld:dashboard_cache");
    }
  }
  window.history.replaceState(null, "", window.location.pathname + window.location.search);
  return { token: handoffToken, org: handoffOrg };
}

export function getToken(): string | null {
  if (typeof window === "undefined") return null;
  const { token: handoffToken } = consumeAuthHash();
  if (handoffToken) return handoffToken;
  const local = localStorage.getItem("token");
  if (local) return local;
  const match = document.cookie.match(/(?:^|;\s*)tld_token=([^;]+)/);
  if (match && match[1]) {
    const decoded = decodeURIComponent(match[1]);
    localStorage.setItem("token", decoded);
    return decoded;
  }
  return null;
}

export function setToken(token: string): void {
  if (typeof window === "undefined") return;
  localStorage.setItem("token", token);
  const maxAge = 60 * 60 * 24 * 7;
  const secure = window.location.protocol === "https:" ? "; Secure" : "";
  document.cookie = `tld_token=${encodeURIComponent(token)}; path=/; max-age=${maxAge}; SameSite=Lax${secure}${getCookieDomain()}`;
}

export function clearToken(): void {
  if (typeof window === "undefined") return;
  localStorage.removeItem("token");
  const secure = window.location.protocol === "https:" ? "; Secure" : "";
  document.cookie = `tld_token=; path=/; max-age=0; SameSite=Lax${secure}${getCookieDomain()}`;
}

export function getStoredSelectedOrg(): string | null {
  if (typeof window === "undefined") return null;
  const { org: handoffOrg } = consumeAuthHash();
  const host = window.location.hostname;
  if (host.endsWith(".org.localhost")) {
    return host.slice(0, -".org.localhost".length) || null;
  }
  if (host.endsWith(".org.thelastdeploy.com")) {
    return host.slice(0, -".org.thelastdeploy.com".length) || null;
  }
  if (host === "localhost" || host === "127.0.0.1" || host === "app.thelastdeploy.com") {
    return "tld";
  }
  return handoffOrg || localStorage.getItem("selected_org");
}

export function buildOrgUrl(orgSlug: string, path: string = "/"): string {
  const cleanPath = path.startsWith("/") ? path : `/${path}`;
  if (typeof window === "undefined") return cleanPath;
  const { protocol, hostname, port } = window.location;
  const portSuffix = port ? `:${port}` : "";
  const isLocal = hostname === "localhost" || hostname.endsWith(".localhost") || hostname === "127.0.0.1";
  const isPlatform = !orgSlug || orgSlug === "tld";

  if (isLocal) {
    const targetHost = isPlatform ? "localhost" : `${orgSlug}.org.localhost`;
    return `${protocol}//${targetHost}${portSuffix}${cleanPath}`;
  }

  const targetHost = isPlatform ? "app.thelastdeploy.com" : `${orgSlug}.org.thelastdeploy.com`;
  return `https://${targetHost}${cleanPath}`;
}

export function buildOrgHandoffUrl(orgSlug: string, path: string = "/"): string {
  const url = buildOrgUrl(orgSlug, path);
  if (typeof window === "undefined") return url;
  if (!url.startsWith(window.location.origin + "/")) {
    const hashParts = [`tld_org=${encodeURIComponent(orgSlug || "tld")}`];
    const token = getToken();
    if (token) {
      hashParts.push(`tld_auth=${encodeURIComponent(token)}`);
    }
    return `${url}#${hashParts.join("&")}`;
  }
  return url;
}

export class ApiError extends Error {
  constructor(message: string, public readonly status: number) {
    super(message);
    this.name = "ApiError";
  }
}

export async function request<T>(path: string, options: RequestInit = {}): Promise<T> {
  const token = getToken();
  const selectedOrg = getStoredSelectedOrg();
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
    ...(options.headers as Record<string, string>),
  };
  if (token) headers["Authorization"] = `Bearer ${token}`;
  if (selectedOrg) {
    headers["X-Organization-Slug"] = selectedOrg;
    headers["X-Organization"] = selectedOrg;
  }

  const baseUrl = getApiBaseUrl();
  const res = await fetch(`${baseUrl}${path}`, { ...options, headers });
  if (!res.ok) {
    const error = await res.json().catch(() => ({ detail: "Request failed" }));
    throw new ApiError(error.detail || "Request failed", res.status);
  }
  return res.json();
}

export async function requestBlob(path: string, extraHeaders: Record<string, string> = {}): Promise<Blob> {
  const token = getToken();
  const res = await fetch(`${getApiBaseUrl()}${path}`, {
    headers: {
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...extraHeaders,
    },
  });
  if (!res.ok) {
    const err = await res.json().catch(() => ({ detail: "Export failed" }));
    throw new Error(err.detail || "Export failed");
  }
  return res.blob();
}

/** After login/register — fetch everything needed and warm the cache. */
export async function warmCache(token: string): Promise<void> {
  try {
    setToken(token);
    const [user, modules] = await Promise.all([
      request<User>("/me"),
      request<ModuleDetail[]>("/modules/all/full?exclude_content=true"),
    ]);
    writeCache({ user, modules });
  } catch {
    // Non-fatal — dashboard will fetch on next load
  }
}
