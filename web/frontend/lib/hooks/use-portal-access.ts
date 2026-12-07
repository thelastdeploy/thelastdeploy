// web/frontend/lib/hooks/use-portal-access.ts

"use client";

import { useEffect, useState } from "react";
import { useAuth } from "@/lib/auth";
import { api } from "@/lib/api";
import { useWorkspaceSync } from "@/lib/hooks/use-workspace-sync";
import {
  canAccessPortalPage,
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

  const [allowed, setAllowed] = useState(true);
  const [checking, setChecking] = useState(true);

  useEffect(() => {
    if (authLoading) return;
    if (!user || orgSlug === "tld") {
      setAllowed(true);
      setChecking(false);
      return;
    }

    setChecking(true);
    api
      .getOrganizations()
      .then((orgs) => {
        const matched = orgs.find((o) => o.slug === orgSlug) || null;
        setAllowed(canAccessPortalPage(user, matched, permission));
      })
      .catch(() => setAllowed(false))
      .finally(() => setChecking(false));
  }, [authLoading, user, orgSlug, permission]);

  return { allowed, checking, orgSlug };
}
