// web/frontend/lib/hooks/use-portal-access.ts

"use client";

import { useEffect, useState } from "react";
import { useAuth } from "@/lib/auth";
import { api } from "@/lib/api";
import { useWorkspaceSync } from "@/lib/hooks/use-workspace-sync";
import {
  canAccessPortalPage,
  hasPlatformOrgAdmin,
  type LEARNER_PORTAL_PERMISSIONS,
} from "@/lib/auth/org-permissions";

/**
 * Checks whether the current user can access a learner portal page
 * (`portal.modules.view`, `portal.paths.view`, or `portal.cohorts.view`)
 * in the active workspace. Platform orgs ('tld') are always accessible.
 */
export function usePortalAccess(
  permission: (typeof LEARNER_PORTAL_PERMISSIONS)[number],
  overrideOrgSlug?: string
) {
  const { user, loading: authLoading } = useAuth();
  const syncedOrg = useWorkspaceSync() || "tld";
  const orgSlug = overrideOrgSlug || syncedOrg;

  // Scope a successful access check to the same learner, workspace, permission,
  // and platform-admin status. Background revalidation must not unmount the
  // page, but a different identity or workspace needs a fresh decision.
  const accessKey = user
    ? JSON.stringify([user.id, orgSlug, permission, hasPlatformOrgAdmin(user)])
    : null;
  const [result, setResult] = useState<{ key: string; allowed: boolean } | null>(null);

  useEffect(() => {
    if (authLoading) return;
    if (!user || accessKey === null) {
      setResult(null);
      return;
    }

    let active = true;
    api
      .getOrganizations()
      .then((orgs) => {
        if (!active) return;
        const matched = orgs.find((o) => o.slug === orgSlug) || null;
        setResult({ key: accessKey, allowed: canAccessPortalPage(user, matched, permission) });
      })
      .catch(() => {
        if (active) setResult({ key: accessKey, allowed: false });
      });
    return () => { active = false; };
  }, [authLoading, user, orgSlug, permission, accessKey]);

  const checking = authLoading || (accessKey !== null && result?.key !== accessKey);
  const allowed = !checking && (accessKey === null
    ? orgSlug === "tld"
    : result?.allowed === true);

  return { allowed, checking, orgSlug };
}
