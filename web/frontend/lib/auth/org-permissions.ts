import type {
  OrganizationMembershipInfo,
  OrganizationResponse,
  User,
} from "@/lib/types";

export const WORKSPACE_MANAGEMENT_PERMISSIONS = [
  "workspace.overview.view",
  "analytics.view",
  "analytics.export",
  "members.view",
  "members.delete",
  "roles.view",
  "roles.manage",
  "roles.assign",
  "invitations.view",
  "invitations.manage",
  "access_requests.view",
  "access_requests.manage",
  "cohorts.view",
  "cohorts.manage",
  "cohorts.members.manage",
  "learning_paths.view",
  "learning_paths.manage",
  "content.view",
  "content.verify",
  "content.status.manage",
  "content.delete",
  "settings.view",
  "settings.analytics.manage",
  "settings.cohorts.manage",
  "settings.content.manage",
  "settings.learning_paths.manage",
  "settings.onboarding.manage",
  "settings.security.manage",
  "audit.view",
] as const;

export const LEARNER_PORTAL_PERMISSIONS = [
  "portal.modules.view",
  "portal.paths.view",
  "portal.cohorts.view",
] as const;

export function hasPlatformOrgAdmin(user: User | null | undefined): boolean {
  if (!user) return false;
  return Boolean(
    user.can_manage_workspaces ||
      user.platform_permissions?.includes("platform.organizations.manage") ||
      user.platform_permissions?.includes("platform.permissions.manage")
  );
}

export function hasOrgPerm(
  user: User | null | undefined,
  org: OrganizationResponse | OrganizationMembershipInfo | null | undefined,
  ...requiredPerms: string[]
): boolean {
  if (hasPlatformOrgAdmin(user)) return true;
  if (!org) return false;
  const perms = org.permissions || [];
  return requiredPerms.some((p) => perms.includes(p));
}

export function canManageWorkspace(
  user: User | null | undefined,
  org: OrganizationResponse | OrganizationMembershipInfo | null | undefined
): boolean {
  if (hasPlatformOrgAdmin(user)) return true;
  if (!org) return false;
  return hasOrgPerm(user, org, ...WORKSPACE_MANAGEMENT_PERMISSIONS);
}

/** Check whether the caller can access a learner portal page (Modules, Paths, Cohorts).
 * Unauthenticated visitors can browse the platform org ('tld') publicly; authenticated users
 * (including in 'tld') must hold the corresponding `portal.*.view` permission in their org role. */
export function canAccessPortalPage(
  user: User | null | undefined,
  org: OrganizationResponse | OrganizationMembershipInfo | null | undefined,
  permission: (typeof LEARNER_PORTAL_PERMISSIONS)[number]
): boolean {
  if (!user) {
    return !org || org.type === "platform" || ("is_platform" in org && Boolean(org.is_platform));
  }
  if (hasPlatformOrgAdmin(user)) return true;
  if (!org) return false;
  const perms = org.permissions || [];
  return perms.includes(permission);
}

