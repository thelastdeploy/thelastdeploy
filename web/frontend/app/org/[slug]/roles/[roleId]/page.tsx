// web/frontend/app/org/[slug]/roles/[roleId]/page.tsx

"use client";

import { useEffect, useMemo, useState } from "react";
import { useParams, useRouter } from "next/navigation";
import { useAuth } from "@/lib/auth";
import { api } from "@/lib/api";
import { hasOrgPerm } from "@/lib/auth/org-permissions";
import { AccessRestricted } from "@/components/shared/access-restricted";
import { EmptyState } from "@/components/shared/empty-state";
import { MatrixCheckbox } from "@/components/ui/matrix-checkbox";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Badge } from "@/components/ui/badge";
import type { OrganizationResponse, OrgPermissionItem, OrgRole } from "@/lib/types";
import {
  AlertCircle,
  ArrowLeft,
  BarChart3,
  BookOpen,
  Check,
  Copy,
  KeyRound,
  Lock,
  RotateCcw,
  Save,
  Search,
  Settings,
  Sliders,
  SlidersHorizontal,
  Users,
  X,
} from "lucide-react";

type OrgDomainKey = "all" | "workspace" | "people" | "learning" | "portal" | "settings";

const ORG_DOMAIN_SECTIONS: { id: OrgDomainKey; label: string; icon: any }[] = [
  { id: "all", label: "All Capabilities", icon: SlidersHorizontal },
  { id: "workspace", label: "Workspace & Analytics", icon: BarChart3 },
  { id: "people", label: "People & Access", icon: Users },
  { id: "learning", label: "Learning & Content", icon: BookOpen },
  { id: "portal", label: "Learner Portal", icon: KeyRound },
  { id: "settings", label: "Settings & Governance", icon: Settings },
];

function getPermissionDomain(key: string): OrgDomainKey {
  if (key.startsWith("portal.")) return "portal";
  if (key.startsWith("workspace.") || key.startsWith("analytics.")) return "workspace";
  if (
    key.startsWith("members.") ||
    key.startsWith("roles.") ||
    key.startsWith("invitations.") ||
    key.startsWith("access_requests.")
  ) {
    return "people";
  }
  if (
    key.startsWith("cohorts.") ||
    key.startsWith("learning_paths.") ||
    key.startsWith("content.")
  ) {
    return "learning";
  }
  return "settings";
}

function formatPermTitle(key: string): string {
  return key
    .split(".")
    .map((part) =>
      part
        .split("_")
        .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
        .join(" ")
    )
    .join(" · ");
}

export default function OrgRoleEditorPage() {
  const router = useRouter();
  const params = useParams();
  const orgSlug = (params?.slug as string) || "";
  const roleIdParam = (params?.roleId as string) || "";
  const isNewRole = roleIdParam === "new";
  const targetRoleId = isNewRole ? null : parseInt(roleIdParam, 10);

  const { user, loading: authLoading } = useAuth();

  const [org, setOrg] = useState<OrganizationResponse | null>(null);
  const [role, setRole] = useState<OrgRole | null>(null);
  const [catalog, setCatalog] = useState<OrgPermissionItem[]>([]);

  const [roleName, setRoleName] = useState("");
  const [roleDesc, setRoleDesc] = useState("");
  const [initialName, setInitialName] = useState("");
  const [initialDesc, setInitialDesc] = useState("");
  const [initialPerms, setInitialPerms] = useState<Set<string>>(new Set());
  const [activePerms, setActivePerms] = useState<Set<string>>(new Set());

  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [saveMessage, setSaveMessage] = useState<string | null>(null);

  const [searchQuery, setSearchQuery] = useState("");
  const [selectedDomain, setSelectedDomain] = useState<OrgDomainKey>("all");
  const [statusFilter, setStatusFilter] = useState<"all" | "granted" | "revoked">("all");
  const [copiedKey, setCopiedKey] = useState<string | null>(null);

  useEffect(() => {
    if (authLoading) return;
    if (!user) {
      router.push("/login");
      return;
    }
    if (!isNewRole && (targetRoleId === null || isNaN(targetRoleId))) {
      setError("Invalid role ID specified.");
      setLoading(false);
      return;
    }
    loadData();
  }, [authLoading, user?.id, orgSlug, roleIdParam]);

  const loadData = async () => {
    setLoading(true);
    setError(null);
    try {
      const orgData = await api.getOrganization(orgSlug);
      if (!hasOrgPerm(user, orgData, "roles.manage")) {
        setError("Access Restricted: You require 'roles.manage' permission to edit organization roles.");
        setLoading(false);
        return;
      }
      setOrg(orgData);

      const [permCatalog, rolesList] = await Promise.all([
        api.getOrgPermissions(orgSlug),
        api.getOrgRoles(orgSlug),
      ]);
      setCatalog(permCatalog);

      if (isNewRole) {
        setRole(null);
        setRoleName("");
        setRoleDesc("");
        setInitialName("");
        setInitialDesc("");
        setInitialPerms(new Set());
        setActivePerms(new Set());
      } else {
        const found = rolesList.find((r) => r.id === targetRoleId);
        if (!found) {
          setError("Role not found in this organization.");
          setLoading(false);
          return;
        }
        setRole(found);
        setRoleName(found.name);
        setRoleDesc(found.description || "");
        setInitialName(found.name);
        setInitialDesc(found.description || "");
        const permSet = new Set(found.permissions || []);
        setInitialPerms(permSet);
        setActivePerms(new Set(permSet));
      }
    } catch (err: any) {
      setError(err.message || "Failed to load role permissions.");
    } finally {
      setLoading(false);
    }
  };

  const isRolesManageLocked = Boolean(
    role && role.can_remove_roles_manage === false && initialPerms.has("roles.manage")
  );

  const diff = useMemo(() => {
    const added: string[] = [];
    const removed: string[] = [];
    activePerms.forEach((p) => {
      if (!initialPerms.has(p)) added.push(p);
    });
    initialPerms.forEach((p) => {
      if (!activePerms.has(p)) removed.push(p);
    });
    const metaChanged =
      roleName.trim() !== initialName.trim() || roleDesc.trim() !== initialDesc.trim();
    return {
      added,
      removed,
      metaChanged,
      hasChanges: added.length > 0 || removed.length > 0 || metaChanged,
    };
  }, [activePerms, initialPerms, roleName, initialName, roleDesc, initialDesc]);

  const handleTogglePerm = (permKey: string) => {
    if (permKey === "roles.manage" && isRolesManageLocked && activePerms.has("roles.manage")) {
      setError(
        role?.is_caller_role
          ? "Self-protection: you cannot remove 'roles.manage' from your own role."
          : "Anti-lockout: at least one active member or role must retain 'roles.manage'."
      );
      return;
    }
    setError(null);
    setSaveMessage(null);
    setActivePerms((prev) => {
      const next = new Set(prev);
      if (next.has(permKey)) next.delete(permKey);
      else next.add(permKey);
      return next;
    });
  };

  const handleGrantDomain = (domain: OrgDomainKey) => {
    setError(null);
    setSaveMessage(null);
    const keys = catalog
      .filter((p) => domain === "all" || getPermissionDomain(p.key) === domain)
      .map((p) => p.key);
    setActivePerms((prev) => {
      const next = new Set(prev);
      keys.forEach((k) => next.add(k));
      return next;
    });
  };

  const handleRevokeDomain = (domain: OrgDomainKey) => {
    setError(null);
    setSaveMessage(null);
    const keys = catalog
      .filter((p) => domain === "all" || getPermissionDomain(p.key) === domain)
      .map((p) => p.key);
    setActivePerms((prev) => {
      const next = new Set(prev);
      keys.forEach((k) => {
        if (k === "roles.manage" && isRolesManageLocked) return;
        next.delete(k);
      });
      return next;
    });
  };

  const handleReset = () => {
    setError(null);
    setSaveMessage(null);
    setRoleName(initialName);
    setRoleDesc(initialDesc);
    setActivePerms(new Set(initialPerms));
  };

  const handleSave = async () => {
    if (!roleName.trim()) {
      setError("Role name is required.");
      return;
    }
    setSaving(true);
    setError(null);
    setSaveMessage(null);
    try {
      if (isNewRole) {
        const created = await api.createOrgRole(orgSlug, {
          name: roleName.trim(),
          description: roleDesc.trim() || undefined,
          permissions: Array.from(activePerms),
        });
        router.replace(`/org/${orgSlug}/roles/${created.id}`);
      } else if (role) {
        const updated = await api.updateOrgRole(orgSlug, role.id, {
          name: roleName.trim(),
          description: roleDesc.trim() || undefined,
          permissions: Array.from(activePerms),
        });
        setRole((prev) => (prev ? { ...prev, ...updated } : updated));
        setInitialName(updated.name);
        setInitialDesc(updated.description || "");
        const permSet = new Set(updated.permissions || []);
        setInitialPerms(permSet);
        setActivePerms(new Set(permSet));
        setSaveMessage("Role permissions saved.");
      }
    } catch (err: any) {
      setError(err.message || "Failed to save role.");
    } finally {
      setSaving(false);
    }
  };

  const filteredCatalog = useMemo(() => {
    return catalog.filter((item) => {
      const domain = getPermissionDomain(item.key);
      if (selectedDomain !== "all" && domain !== selectedDomain) return false;
      const isGranted = activePerms.has(item.key);
      if (statusFilter === "granted" && !isGranted) return false;
      if (statusFilter === "revoked" && isGranted) return false;
      if (searchQuery.trim()) {
        const q = searchQuery.toLowerCase();
        const title = formatPermTitle(item.key).toLowerCase();
        if (
          !item.key.toLowerCase().includes(q) &&
          !(item.description || "").toLowerCase().includes(q) &&
          !title.includes(q)
        ) {
          return false;
        }
      }
      return true;
    });
  }, [catalog, selectedDomain, statusFilter, searchQuery, activePerms]);

  const domainCounts = useMemo(() => {
    const counts: Record<OrgDomainKey, { granted: number; total: number }> = {
      all: { granted: 0, total: 0 },
      workspace: { granted: 0, total: 0 },
      people: { granted: 0, total: 0 },
      learning: { granted: 0, total: 0 },
      portal: { granted: 0, total: 0 },
      settings: { granted: 0, total: 0 },
    };
    catalog.forEach((item) => {
      const domain = getPermissionDomain(item.key);
      const isGranted = activePerms.has(item.key);
      counts.all.total += 1;
      if (isGranted) counts.all.granted += 1;
      counts[domain].total += 1;
      if (isGranted) counts[domain].granted += 1;
    });
    return counts;
  }, [catalog, activePerms]);

  const copyKeyToClipboard = (key: string) => {
    navigator.clipboard.writeText(key);
    setCopiedKey(key);
    setTimeout(() => setCopiedKey(null), 1800);
  };

  if (authLoading || loading) {
    return (
      <div className="min-h-[calc(100vh-64px)] flex items-center justify-center">
        <span className="text-muted-foreground text-sm font-mono">Loading role permissions...</span>
      </div>
    );
  }

  if (error && !org) {
    return (
      <AccessRestricted
        title="Access Denied"
        message={error}
        backHref={`/org/${orgSlug}?tab=roles`}
        backLabel="Return to Organization Roles"
        icon={<AlertCircle className="h-7 w-7 text-destructive" />}
      />
    );
  }

  if (error && !isNewRole && !role) {
    return (
      <AccessRestricted
        title="Role Unavailable"
        message={error}
        backHref={`/org/${orgSlug}?tab=roles`}
        backLabel="Return to Organization Roles"
        icon={<AlertCircle className="h-7 w-7 text-destructive" />}
      />
    );
  }

  return (
    <div className="min-h-[calc(100vh-64px)] bg-background text-foreground pb-12">
      {/* Sticky Top Header */}
      <div className="border-b border-border bg-card/40 backdrop-blur-md sticky top-16 z-30">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4">
          <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-4">
            <div className="flex items-center gap-3">
              <Button
                variant="ghost"
                size="sm"
                onClick={() => router.push(`/org/${orgSlug}?tab=roles`)}
                className="rounded-none h-8 px-2 cursor-pointer -ml-2 text-muted-foreground hover:text-foreground"
              >
                <ArrowLeft className="h-4 w-4" />
              </Button>
              <div className="h-9 w-9 rounded-none bg-[var(--accent-primary)]/10 border border-[var(--accent-primary)]/30 flex items-center justify-center text-[var(--accent-primary)]">
                <KeyRound className="h-4 w-4" />
              </div>
              <div>
                <h1 className="text-xl font-bold tracking-tight flex items-center gap-2">
                  <span>{isNewRole ? "Create Custom Role" : role?.name}</span>
                  {role?.slug && (
                    <Badge
                      variant="outline"
                      className="text-[10px] font-mono rounded-none border-border text-muted-foreground"
                    >
                      {role.slug}
                    </Badge>
                  )}
                  {role?.is_caller_role && (
                    <Badge
                      variant="outline"
                      className="text-[10px] bg-amber-500/10 text-amber-500 border-amber-500/30 font-mono rounded-none"
                    >
                      Your Role
                    </Badge>
                  )}
                </h1>
                <p className="text-xs text-muted-foreground font-mono">
                  {org?.name} •{" "}
                  {isNewRole
                    ? "New organization role"
                    : `${role?.member_count ?? 0} ${
                        role?.member_count === 1 ? "member" : "members"
                      }`}
                </p>
              </div>
            </div>

            <div className="flex items-center gap-3">
              <div className="text-right hidden sm:block">
                <p className="text-xs text-muted-foreground font-mono">Granted Permissions</p>
                <p className="text-lg font-bold font-mono text-[var(--accent-primary)]">
                  {activePerms.size}{" "}
                  <span className="text-xs text-muted-foreground font-normal">
                    / {catalog.length} Active
                  </span>
                </p>
              </div>
              <Button
                variant="outline"
                size="sm"
                onClick={handleReset}
                disabled={!diff.hasChanges || saving}
                className="h-9 px-3.5 text-xs font-semibold text-muted-foreground hover:text-foreground rounded-none border-border cursor-pointer gap-1.5 disabled:opacity-40 disabled:cursor-not-allowed"
              >
                <RotateCcw className="h-3.5 w-3.5" />
                <span>Reset</span>
              </Button>
              <Button
                size="sm"
                onClick={handleSave}
                disabled={saving || (!isNewRole && !diff.hasChanges) || !roleName.trim()}
                className="h-9 px-4 text-xs font-bold rounded-none bg-[var(--accent-primary)] text-white dark:text-black hover:opacity-90 cursor-pointer gap-1.5 disabled:opacity-40 disabled:cursor-not-allowed"
              >
                <Save className="h-3.5 w-3.5" />
                <span>
                  {saving ? "Saving..." : isNewRole ? "Create Role" : "Save Changes"}
                </span>
              </Button>
            </div>
          </div>
        </div>
      </div>

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-6 space-y-6">
        {error && (
          <div className="p-3 bg-red-500/10 border border-red-500/20 text-red-400 text-xs font-mono">
            {error}
          </div>
        )}
        {saveMessage && (
          <div className="p-3 bg-emerald-500/10 border border-emerald-500/20 text-emerald-500 text-xs font-mono">
            {saveMessage}
          </div>
        )}

        {/* Role Details */}
        <div className="relative pb-6">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-foreground">Role Name</label>
              <Input
                value={roleName}
                onChange={(e) => setRoleName(e.target.value)}
                placeholder="e.g. Cohort Manager"
                required
                className="rounded-none text-xs h-9"
              />
            </div>
            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-foreground">
                Description (Optional)
              </label>
              <Input
                value={roleDesc}
                onChange={(e) => setRoleDesc(e.target.value)}
                placeholder="Short summary of what this role manages"
                className="rounded-none text-xs h-9"
              />
            </div>
          </div>
          <div className="matrix-line-h bottom-0" />
        </div>

        {/* Permissions Matrix */}
        <div className="grid grid-cols-1 lg:grid-cols-4 relative overflow-visible">
          {/* Left Column: Domain Selector */}
          <div className="relative lg:pr-6 pb-6 lg:pb-0 space-y-6">
            <div>
              <div className="pb-3">
                <h3 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground flex items-center gap-2">
                  <Sliders className="h-3.5 w-3.5 text-[var(--accent-primary)]" /> Capability Domains
                </h3>
              </div>
              <div className="space-y-1">
                {ORG_DOMAIN_SECTIONS.map((sec) => {
                  const Icon = sec.icon;
                  const count = domainCounts[sec.id] || { granted: 0, total: 0 };
                  const isSelected = selectedDomain === sec.id;
                  return (
                    <button
                      key={sec.id}
                      onClick={() => setSelectedDomain(sec.id)}
                      className={`w-full flex items-center justify-between p-2.5 rounded-none border text-xs font-medium transition-all text-left cursor-pointer ${
                        isSelected
                          ? "bg-[var(--accent-primary)]/10 text-foreground border-[var(--accent-primary)]"
                          : "bg-transparent text-muted-foreground border-transparent hover:text-foreground hover:bg-muted/30"
                      }`}
                    >
                      <div className="flex items-center gap-2.5 truncate">
                        <Icon
                          className={`h-4 w-4 shrink-0 ${
                            isSelected ? "text-[var(--accent-primary)]" : "text-muted-foreground"
                          }`}
                        />
                        <span className="truncate">{sec.label}</span>
                      </div>
                      <Badge
                        variant="secondary"
                        className={`text-[10px] font-mono shrink-0 ml-2 rounded-none ${
                          count.granted === count.total && count.total > 0
                            ? "bg-emerald-500/10 text-emerald-400 border border-emerald-500/30"
                            : count.granted > 0
                            ? "bg-muted text-foreground"
                            : "bg-muted/50 text-muted-foreground"
                        }`}
                      >
                        {count.granted}/{count.total}
                      </Badge>
                    </button>
                  );
                })}
              </div>
            </div>

            {diff.hasChanges && (
              <div className="p-4 border border-amber-500/30 bg-amber-500/5 space-y-2 text-xs font-mono">
                <p className="font-bold text-amber-500 uppercase text-[11px]">Unsaved Changes</p>
                {diff.metaChanged && <p className="text-muted-foreground">• Role metadata modified</p>}
                {diff.added.length > 0 && (
                  <p className="text-emerald-500">+ {diff.added.length} permission(s) granted</p>
                )}
                {diff.removed.length > 0 && (
                  <p className="text-red-400">- {diff.removed.length} permission(s) revoked</p>
                )}
              </div>
            )}
            <div className="matrix-line-v right-0 hidden lg:block" />
            <div className="matrix-line-h bottom-0 lg:hidden" />
          </div>

          {/* Right Column: Filter Bar & Permissions List */}
          <div className="lg:col-span-3 lg:pl-6 pt-6 lg:pt-0 space-y-4">
            <div className="relative pb-4 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
              <div className="relative flex-1">
                <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-3.5 w-3.5 text-muted-foreground" />
                <Input
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder="Search permissions by key or description..."
                  className="pl-9 h-8 text-xs rounded-none bg-background"
                />
              </div>
              <div className="flex items-center gap-1.5 flex-wrap">
                {(["all", "granted", "revoked"] as const).map((st) => (
                  <Button
                    key={st}
                    size="sm"
                    variant={statusFilter === st ? "default" : "outline"}
                    onClick={() => setStatusFilter(st)}
                    className={`h-8 px-2.5 text-[11px] font-mono uppercase rounded-none cursor-pointer ${
                      statusFilter === st
                        ? "bg-[var(--accent-primary)] text-white dark:text-black"
                        : ""
                    }`}
                  >
                    {st}
                  </Button>
                ))}
                <Button
                  size="sm"
                  variant="outline"
                  onClick={() => handleGrantDomain(selectedDomain)}
                  className="h-8 px-2.5 text-[11px] font-mono rounded-none cursor-pointer"
                >
                  Grant Domain
                </Button>
                <Button
                  size="sm"
                  variant="outline"
                  onClick={() => handleRevokeDomain(selectedDomain)}
                  className="h-8 px-2.5 text-[11px] font-mono text-red-600 dark:text-red-400 hover:text-red-700 dark:hover:text-red-300 hover:bg-red-500/10 rounded-none cursor-pointer"
                >
                  Revoke Domain
                </Button>
              </div>
              <div className="matrix-line-h bottom-0" />
            </div>

            {filteredCatalog.length === 0 ? (
              <EmptyState
                description="No permissions match your current filters."
                action={
                  <Button
                    variant="outline"
                    size="sm"
                    onClick={() => {
                      setSearchQuery("");
                      setSelectedDomain("all");
                      setStatusFilter("all");
                    }}
                    className="rounded-none text-xs font-semibold cursor-pointer"
                  >
                    Clear Filters
                  </Button>
                }
              />
            ) : (
              <div className="relative overflow-visible">
                {filteredCatalog.map((perm, idx) => {
                  const checked = activePerms.has(perm.key);
                  const isLocked =
                    perm.key === "roles.manage" && checked && isRolesManageLocked;
                  const isLast = idx === filteredCatalog.length - 1;

                  return (
                    <div key={perm.key} className="relative py-1.5">
                      <div
                        onClick={() => !isLocked && handleTogglePerm(perm.key)}
                        className={`matrix-hover-cell flex items-start justify-between gap-4 p-4 transition-colors ${
                          isLocked
                            ? "opacity-80 cursor-not-allowed bg-muted/20"
                            : "cursor-pointer"
                        }`}
                      >
                        <div className="flex items-start gap-3.5 min-w-0 flex-1">
                          <MatrixCheckbox
                            size="sm"
                            checked={checked}
                            disabled={isLocked}
                            onCheckedChange={() => !isLocked && handleTogglePerm(perm.key)}
                            className="mt-0.5"
                          />
                          <div className="min-w-0 flex-1 space-y-1">
                            <div className="flex items-center gap-2 flex-wrap">
                              <span className="text-sm font-bold text-foreground">
                                {formatPermTitle(perm.key)}
                              </span>
                              <button
                                type="button"
                                onClick={(e) => {
                                  e.stopPropagation();
                                  copyKeyToClipboard(perm.key);
                                }}
                                className="inline-flex items-center gap-1 px-1.5 py-0.5 text-[10px] font-mono bg-muted text-muted-foreground hover:text-foreground border border-border cursor-pointer"
                                title="Copy permission key"
                              >
                                <span>{perm.key}</span>
                                {copiedKey === perm.key ? (
                                  <Check className="h-2.5 w-2.5 text-[var(--accent-primary)]" />
                                ) : (
                                  <Copy className="h-2.5 w-2.5" />
                                )}
                              </button>
                              {isLocked && (
                                <span className="inline-flex items-center gap-1 text-[10px] font-mono px-1.5 py-0.5 bg-amber-500/10 text-amber-500 border border-amber-500/20">
                                  <Lock className="h-2.5 w-2.5" />
                                  {role?.is_caller_role
                                    ? "Locked (Your Role)"
                                    : "Locked (Critical Role)"}
                                </span>
                              )}
                            </div>
                            <p className="text-xs text-muted-foreground">{perm.description}</p>
                          </div>
                        </div>

                        <Badge
                          variant="outline"
                          className={`rounded-none text-[10px] font-mono uppercase shrink-0 ${
                            checked
                              ? "border-emerald-500/30 bg-emerald-500/10 text-emerald-500"
                              : "border-border text-muted-foreground"
                          }`}
                        >
                          {checked ? "Granted" : "Revoked"}
                        </Badge>
                      </div>
                      {!isLast && <div className="matrix-line-h bottom-0" />}
                    </div>
                  );
                })}
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}

