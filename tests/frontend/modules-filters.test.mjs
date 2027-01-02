import assert from "node:assert/strict";
import { after, before, test } from "node:test";
import { mkdir } from "node:fs/promises";
import { join } from "node:path";
import { chromium } from "playwright-core";

const frontend = process.env.TLD_FRONTEND_URL ?? "http://127.0.0.1:19413";
const api = process.env.TLD_MOCK_API_URL ?? "http://127.0.0.1:19414";
const learner = {
  id: 1, username: "fixture-learner", email: "fixture@example.invalid",
  xp: 0, unverified_xp: 0, is_maintainer: false, is_admin: false,
  platform_permissions: [], completed_labs: [], completed_sections: [],
};
const makeModule = (id, title, topic, difficulty) => ({
  id, title, topic, difficulty, description: title, estimated_minutes: 10,
  total_xp: 10, total_sections: 1, completed_sections: 0,
  author: { name: "Fixture", is_official: true },
});
const modules = [
  makeModule("linux-basics", "Linux Basics", "linux", "beginner"),
  makeModule("linux-advanced", "Linux Advanced", "linux", "advanced"),
  makeModule("docker-basics", "Docker Basics", "docker", "beginner"),
];

let browser;
before(async () => {
  browser = await chromium.launch({
    executablePath: process.env.CHROME_PATH || undefined,
    headless: true,
  });
});
after(async () => browser?.close());

async function fixture(t, options = {}) {
  const context = await browser.newContext();
  t.after(() => context.close());
  let status = options.initialStatus ?? 200;
  let permissions = ["portal.modules.view"];
  let orgGate;
  let meRequests = 0;
  let moduleRequests = 0;
  const orgStarted = [];
  await context.addInitScript(({ learner, modules }) => {
    if (!sessionStorage.getItem("fixture-initialized")) {
      localStorage.setItem("token", "fixture-token");
      localStorage.setItem("device_key", "fixture-device");
      sessionStorage.setItem("tld:dashboard:cache", JSON.stringify({ user: learner, modules }));
      sessionStorage.setItem("fixture-initialized", "true");
    }
  }, { learner, modules });
  await context.route("**/*", async (route) => {
    const url = new URL(route.request().url());
    if (url.origin === new URL(frontend).origin) return route.continue();
    if (url.origin !== new URL(api).origin) return route.abort();
    const headers = {
      "access-control-allow-origin": "*",
      "access-control-allow-methods": "GET,OPTIONS",
      "access-control-allow-headers": "*",
    };
    const respond = (json, code = 200) => route.fulfill({ status: code, headers, json });
    if (route.request().method() === "OPTIONS") return route.fulfill({ status: 204, headers });
    if (url.pathname === "/me") {
      meRequests++;
      return status === 200 ? respond(learner) : respond({ detail: "Fixture check failed" }, status);
    }
    if (url.pathname === "/organizations") {
      for (const resolve of orgStarted.splice(0)) resolve();
      if (orgGate) await orgGate;
      return respond([{
        id: 1, name: "TLD Fixture", slug: "tld", type: "platform", is_platform: true,
        status: "active", permissions, roles: ["learner"], domains: [], total_xp: 0,
        unverified_xp: 0, joined_at: "2026-01-01",
      }]);
    }
    if (url.pathname === "/modules") {
      moduleRequests++;
      return respond({ modules });
    }
    if (url.pathname === "/modules/all/full") return respond(modules);
    return respond({ detail: "Unexpected fixture endpoint" }, 404);
  });
  const page = await context.newPage();
  await page.goto(frontend + (options.path ?? "/modules"));
  const search = page.getByPlaceholder("Search modules...");
  await search.waitFor();
  if (status === 200) await page.getByText("fixture-learner", { exact: true }).waitFor();
  return {
    page, context, search, requests: () => ({ meRequests, moduleRequests }),
    expire: () => { status = 401; },
    networkError: () => { status = 503; },
    revoke: () => { permissions = []; },
    holdOrganizations: () => {
      let release;
      orgGate = new Promise((resolve) => { release = resolve; });
      const started = new Promise((resolve) => orgStarted.push(resolve));
      return { started, release: () => { release(); orgGate = undefined; } };
    },
  };
}

const focus = (page) => page.evaluate(() => window.dispatchEvent(new Event("focus")));
const afterRender = (page) => page.evaluate(() =>
  new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve))));
const card = (page, title) => page.getByRole("heading", { name: title, exact: true });
async function screenshot(page, name) {
  const directory = process.env.TLD_SCREENSHOT_DIR;
  if (!directory) return;
  await mkdir(directory, { recursive: true });
  await page.screenshot({ path: join(directory, name + ".png") });
}

test("tab/app focus preserves the mounted grid and refresh restores all filters", { timeout: 45_000 }, async (t) => {
  const { page, context, search, holdOrganizations, requests } = await fixture(t, {
    path: "/modules?source=fixture#section",
  });
  await page.getByRole("button", { name: "Linux", exact: true }).click();
  await page.getByRole("button", { name: "Beginner", exact: true }).click();
  await search.pressSequentially("Basics");
  await card(page, "Linux Basics").waitFor();
  assert.equal(await card(page, "Docker Basics").count(), 0);
  await screenshot(page, "filtered-before-focus");
  const before = requests();
  await search.evaluate((node) => { node.dataset.fixtureIdentity = "mounted"; });
  const held = holdOrganizations();
  try {
    const other = await context.newPage();
    await page.bringToFront();
    await other.close();
    await focus(page);
    await held.started;
    await afterRender(page);
    await screenshot(page, "during-focus-recheck");
    assert.equal(await search.count(), 1, "grid unmounted during background access check");
    assert.equal(await search.getAttribute("data-fixture-identity"), "mounted");
    assert.equal(await search.inputValue(), "Basics");
  } finally {
    held.release();
  }
  assert.ok(requests().meRequests > before.meRequests, "session was not revalidated");
  assert.equal(requests().moduleRequests, before.moduleRequests, "modules reloaded on focus");
  await page.waitForFunction(() => {
    const params = new URLSearchParams(location.search);
    return params.get("topic") === "linux" && params.get("difficulty") === "beginner" && params.get("q") === "Basics";
  });
  assert.equal(new URL(page.url()).searchParams.get("source"), "fixture");
  assert.equal(new URL(page.url()).hash, "#section");
  await page.reload();
  await search.waitFor();
  assert.equal(await search.inputValue(), "Basics");
  await card(page, "Linux Basics").waitFor();
  assert.equal(await card(page, "Linux Advanced").count(), 0);
  assert.equal(await card(page, "Docker Basics").count(), 0);
  await screenshot(page, "after-refresh");
});

test("clear all and invalid query values behave predictably", { timeout: 45_000 }, async (t) => {
  const { page, search } = await fixture(t, { path: "/modules?topic=unknown&difficulty=unknown&q=unmatched&source=fixture" });
  await search.waitFor();
  assert.equal(await search.inputValue(), "unmatched");
  await page.getByRole("button", { name: "Clear all filters" }).click();
  await card(page, "Docker Basics").waitFor();
  await card(page, "Linux Advanced").waitFor();
  const params = new URL(page.url()).searchParams;
  assert.equal(params.get("source"), "fixture");
  assert.equal(params.has("topic") || params.has("difficulty") || params.has("q"), false);
});

test("a revoked portal permission still blocks authenticated access", { timeout: 45_000 }, async (t) => {
  const { page, revoke } = await fixture(t);
  revoke();
  await focus(page);
  await page.getByText("Modules Access Restricted", { exact: true }).waitFor();
  assert.equal(await page.getByPlaceholder("Search modules...").count(), 0);
});

test("confirmed session expiry clears authentication and cached session", { timeout: 45_000 }, async (t) => {
  const { page, expire } = await fixture(t);
  expire();
  await focus(page);
  await page.getByRole("link", { name: "Login", exact: true }).waitFor();
  assert.deepEqual(await page.evaluate(() => [
    localStorage.getItem("token"), localStorage.getItem("device_key"),
    sessionStorage.getItem("tld:dashboard:cache"),
  ]), [null, null, null]);
});

test("an already expired session is discarded on initial load", { timeout: 45_000 }, async (t) => {
  const { page } = await fixture(t, { initialStatus: 401 });
  await page.getByRole("link", { name: "Login", exact: true }).waitFor();
  assert.deepEqual(await page.evaluate(() => [
    localStorage.getItem("token"), localStorage.getItem("device_key"),
    sessionStorage.getItem("tld:dashboard:cache"),
  ]), [null, null, null]);
});

test("a transient refresh error does not log the learner out", { timeout: 45_000 }, async (t) => {
  const { page, search, networkError } = await fixture(t);
  networkError();
  const response = page.waitForResponse((r) => r.url() === api + "/me" && r.status() === 503);
  await focus(page);
  await response;
  await afterRender(page);
  await page.getByText("fixture-learner", { exact: true }).waitFor();
  assert.equal(await search.count(), 1);
});
