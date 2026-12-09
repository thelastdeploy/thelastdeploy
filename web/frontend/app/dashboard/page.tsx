// web/frontend/app/dashboard/page.tsx
// v2026.08.2

"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/auth";
import { useDashboardCache } from "@/lib/dashboard/use-dashboard-cache";
import { OrganizationMembershipInfo, CohortResponse, LearningPathResponse } from "@/lib/types";
import { api } from "@/lib/api";
import { useWorkspaceSync } from "@/lib/hooks/use-workspace-sync";
import { LoadingSpinner } from "@/components/shared/loading-spinner";
import { Avatar, AvatarFallback } from "@/components/ui/avatar";
import { SectionBadge } from "@/components/dashboard/section-badge";
import { getRank, getNextRank, getXpProgress } from "@/lib/ranks";
import {
  isModuleComplete,
  isModuleInProgress,
  getModuleRecencyIndex,
} from "@/lib/dashboard/module-progress";
import { ArrowRight, CheckCircle2, BookOpen, Calendar, Copy, Check, ExternalLink } from "lucide-react";
import Link from "next/link";

const MAX_RECENT_PATHS = 4;
const MAX_RECENT_COHORTS = 4;
const MAX_RECENT_MODULES = 4;
const MAX_RECENT_LABS = 10;

export default function DashboardPage() {
  const { user: authUser, loading: authLoading } = useAuth();
  const router = useRouter();
  const { data, loading } = useDashboardCache();
  const [activeOrgInfo, setActiveOrgInfo] = useState<OrganizationMembershipInfo | null>(null);
  const [cohorts, setCohorts] = useState<CohortResponse[]>([]);
  const [learningPaths, setLearningPaths] = useState<LearningPathResponse[]>([]);
  const [copiedInstall, setCopiedInstall] = useState(false);
  const selectedOrg = useWorkspaceSync();

  const installCommand = "curl -fsSL https://install.thelastdeploy.com | sh";
  const cliDocsUrl = process.env.NEXT_PUBLIC_DOCS_URL
    ? `${process.env.NEXT_PUBLIC_DOCS_URL.replace(/\/$/, "")}/getting-started/installation`
    : process.env.NEXT_PUBLIC_LANDING_URL
    ? `${process.env.NEXT_PUBLIC_LANDING_URL.replace(/\/$/, "")}/docs/getting-started/installation`
    : typeof window !== "undefined" &&
      (window.location.hostname === "localhost" ||
        window.location.hostname.endsWith(".localhost") ||
        window.location.hostname === "127.0.0.1")
    ? "http://localhost:9002/docs/getting-started/installation"
    : "https://docs.thelastdeploy.com/getting-started/installation";
  const handleCopyInstall = () => {
    navigator.clipboard.writeText(installCommand);
    setCopiedInstall(true);
    setTimeout(() => setCopiedInstall(false), 2000);
  };

  useEffect(() => {
    if (!authLoading && !authUser) router.push("/login");
  }, [authUser, authLoading, router]);

  useEffect(() => {
    const fetchOrgData = async () => {
      try {
        const orgs = await api.getOrganizations();
        const current =
          orgs.find((o) => o.slug === selectedOrg) ||
          orgs.find((o) => o.is_platform || o.type === "platform") ||
          orgs[0] ||
          null;
        setActiveOrgInfo(current);

        if (current && !current.is_platform && current.type !== "platform") {
          const [cList, lpList] = await Promise.all([
            api.getCohorts(current.slug).catch(() => []),
            api.getLearningPaths(current.slug).catch(() => []),
          ]);
          setCohorts(cList);
          setLearningPaths(lpList);
        } else {
          setCohorts([]);
          setLearningPaths([]);
        }
      } catch {
        // Non-blocking
      }
    };

    fetchOrgData();
  }, [selectedOrg]);

  if (authLoading || (loading && !data)) return <LoadingSpinner className="py-40" />;
  if (!data) return null;

  const { user, modules } = data;
  const rank = getRank(user.xp);
  const nextRank = getNextRank(user.xp);
  const xpProgress = getXpProgress(user.xp);

  const labToModule: Record<string, string> = {};
  modules.forEach((m) =>
    m.sections.forEach((s) =>
      s.labs.forEach((l) => {
        labToModule[l.id] = m.id;
      })
    )
  );

  const completedModules = modules.filter((m) => isModuleComplete(m, user));

  const activeModules = modules
    .filter((m) => isModuleComplete(m, user) || isModuleInProgress(m, user))
    .sort((a, b) => getModuleRecencyIndex(a, user) - getModuleRecencyIndex(b, user));

  const activeModulesToShow = activeModules.slice(0, MAX_RECENT_MODULES);

  const isInstitutional = Boolean(
    activeOrgInfo && !activeOrgInfo.is_platform && activeOrgInfo.type !== "platform"
  );
  const recentPaths = isInstitutional ? learningPaths.slice(0, MAX_RECENT_PATHS) : [];
  const recentCohorts = isInstitutional ? cohorts.slice(0, MAX_RECENT_COHORTS) : [];

  const hasLearningPaths = recentPaths.length > 0;
  const hasModules = activeModulesToShow.length > 0;
  const hasLabs = user.completed_labs.length > 0;
  const hasCohorts = recentCohorts.length > 0;

  return (
    <div className="max-w-7xl mx-auto px-4 py-10">
      {/* Top Identity Header — Frameless with bottom matrix line */}
      <div className="relative pb-8 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-6">
        <div className="flex items-center gap-5">
          <Avatar className="h-16 w-16 rounded-none border-2" style={{ borderColor: rank.color }}>
            <AvatarFallback
              className="rounded-none text-xl font-black font-mono"
              style={{ backgroundColor: `${rank.color}20`, color: rank.color }}
            >
              {user.username.slice(0, 2).toUpperCase()}
            </AvatarFallback>
          </Avatar>
          <div>
            <div className="flex items-center gap-2.5 mb-1 flex-wrap">
              <h1 className="text-2xl font-black tracking-tight text-foreground">{user.username}</h1>
              <span
                className="text-[11px] font-mono font-bold uppercase px-2 py-0.5 rounded-none border"
                style={{
                  color: rank.color,
                  borderColor: `${rank.color}40`,
                  backgroundColor: `${rank.color}15`,
                }}
              >
                {rank.label}
              </span>
            </div>
            <p className="text-muted-foreground text-xs font-mono">{user.email}</p>
            {nextRank && (
              <p className="text-xs text-muted-foreground mt-1.5">
                <span style={{ color: rank.color }} className="font-mono font-bold">
                  {xpProgress.needed - xpProgress.current} XP
                </span>{" "}
                to reach{" "}
                <span style={{ color: nextRank.color }} className="font-bold">
                  {nextRank.label}
                </span>
              </p>
            )}
          </div>
        </div>

        <div className="w-full sm:w-72">
          <div className="flex justify-between text-xs text-muted-foreground mb-2">
            <span className="font-mono uppercase tracking-wider text-[11px]">Rank Progress</span>
            <span className="font-mono font-bold" style={{ color: rank.color }}>
              {xpProgress.current} / {xpProgress.needed || "MAX"}
            </span>
          </div>
          <div className="h-2 rounded-none bg-muted overflow-hidden">
            <div
              className="h-full rounded-none transition-all duration-700"
              style={{
                width: `${xpProgress.pct}%`,
                backgroundColor: rank.color,
              }}
            />
          </div>
          <p className="text-[11px] text-muted-foreground mt-1.5">{rank.description}</p>
        </div>

        <div className="matrix-line-h bottom-0" />
      </div>

      {/* 4-Column Open Matrix KPI Strip */}
      <div className="relative overflow-visible">
        <div className="matrix-line-v left-1/4 hidden md:block" />
        <div className="matrix-line-v left-2/4 hidden md:block" />
        <div className="matrix-line-v left-3/4 hidden md:block" />

        <div className="grid grid-cols-2 md:grid-cols-4">
          <div className="p-5 sm:p-6 flex flex-col justify-between gap-1.5">
            <span className="text-[11px] font-mono uppercase text-muted-foreground">Total XP</span>
            <p className="text-2xl font-black font-mono text-[var(--accent-primary)]">{user.xp}</p>
            <span className="text-[11px] font-mono text-muted-foreground">
              {user.unverified_xp > 0 ? (
                <span className="text-amber-500 font-semibold">
                  +{user.unverified_xp} unverified XP
                </span>
              ) : (
                "Verified skill points"
              )}
            </span>
          </div>

          <div className="p-5 sm:p-6 flex flex-col justify-between gap-1.5">
            <span className="text-[11px] font-mono uppercase text-muted-foreground">
              Completed Labs
            </span>
            <p className="text-2xl font-black font-mono text-foreground">
              {user.completed_labs.length}
            </p>
            <span className="text-[11px] font-mono text-muted-foreground">
              Hands-on terminals passed
            </span>
          </div>

          <div className="p-5 sm:p-6 flex flex-col justify-between gap-1.5">
            <span className="text-[11px] font-mono uppercase text-muted-foreground">
              Completed Modules
            </span>
            <p className="text-2xl font-black font-mono text-emerald-400">
              {completedModules.length}
            </p>
            <span className="text-[11px] font-mono text-muted-foreground">
              of {modules.length} total modules
            </span>
          </div>

          <div className="p-5 sm:p-6 flex flex-col justify-between gap-1.5">
            <span className="text-[11px] font-mono uppercase text-muted-foreground">
              Current Rank
            </span>
            <p className="text-xl font-black" style={{ color: rank.color }}>
              {rank.label}
            </p>
            <span className="text-[11px] font-mono text-muted-foreground">
              {nextRank ? `Next: ${nextRank.label}` : "Maximum tier"}
            </span>
          </div>
        </div>

        <div className="matrix-line-h bottom-0" />
      </div>

      {/* Main 2-Column Open Matrix */}
      <div className="relative overflow-visible grid grid-cols-1 lg:grid-cols-3">
        <div className="matrix-line-v left-2/3 hidden lg:block" />

        {/* Left 2 Columns: Learning Paths, Recent Modules, Recent Labs */}
        <div className="lg:col-span-2 flex flex-col">
          {/* Recent Learning Paths (hidden when empty) */}
          {hasLearningPaths && (
            <div className="relative p-6 space-y-4">
              <div className="flex items-center justify-between">
                <h2 className="text-base font-semibold tracking-tight text-foreground">
                  Recent Learning Paths
                </h2>
                <Link
                  href="/paths"
                  className="text-xs font-mono font-bold flex items-center gap-1 hover:opacity-80 text-[var(--accent-primary)]"
                >
                  Browse all <ArrowRight className="h-3 w-3" />
                </Link>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-2 relative overflow-visible">
                {recentPaths.map((lp, idx) => {
                  const isRightCol = idx % 2 === 1;
                  const isLastItem = idx === recentPaths.length - 1;
                  const isLastRowMd =
                    idx >= recentPaths.length - (recentPaths.length % 2 === 0 ? 2 : 1);

                  return (
                    <div key={lp.id} className="relative p-2.5">
                      <Link
                        href={`/paths/${lp.id}?org=${encodeURIComponent(selectedOrg || "tld")}`}
                        className="block h-full"
                      >
                        <div className="matrix-hover-cell p-4 h-full flex flex-col justify-between gap-3 cursor-pointer">
                          <div>
                            <div className="flex items-center justify-between mb-1.5 gap-2">
                              <span className="font-bold text-sm text-foreground">{lp.name}</span>
                              <span className="text-[10px] font-mono text-[var(--accent-primary)] bg-[var(--accent-primary)]/10 border border-[var(--accent-primary)]/20 px-2 py-0.5 rounded-none shrink-0">
                                {lp.module_count} modules
                              </span>
                            </div>
                            {lp.description && (
                              <p className="text-xs text-muted-foreground line-clamp-2">
                                {lp.description}
                              </p>
                            )}
                          </div>
                          <div className="flex items-center gap-1.5 text-[11px] font-mono text-muted-foreground">
                            <BookOpen className="h-3.5 w-3.5" />
                            <span>Custom Curriculum</span>
                          </div>
                        </div>
                      </Link>
                      {!isRightCol && <div className="matrix-line-v right-0 hidden md:block" />}
                      {!isLastItem && (
                        <div
                          className={`matrix-line-h bottom-0 ${isLastRowMd ? "md:hidden" : ""}`}
                        />
                      )}
                    </div>
                  );
                })}
              </div>

              {(hasModules || hasLabs) && <div className="matrix-line-h bottom-0" />}
            </div>
          )}

          {/* Recent Modules (hidden when empty) */}
          {hasModules && (
            <div className="relative p-6 space-y-4">
              <div className="flex items-center justify-between">
                <h2 className="text-base font-semibold tracking-tight text-foreground">
                  Recent Modules
                </h2>
                <Link
                  href="/modules"
                  className="text-xs font-mono font-bold flex items-center gap-1 hover:opacity-80 text-[var(--accent-primary)]"
                >
                  Browse all <ArrowRight className="h-3 w-3" />
                </Link>
              </div>

              <div className="divide-y divide-border/50 border-t border-border/50">
                {activeModulesToShow.map((m) => {
                  const isComplete = isModuleComplete(m, user);
                  if (isComplete) {
                    return (
                      <Link key={m.id} href={`/modules/${m.id}`} className="block">
                        <div className="matrix-hover-cell flex items-center justify-between px-3 py-3.5 cursor-pointer">
                          <div className="flex items-center gap-3">
                            <CheckCircle2 className="h-4 w-4 shrink-0 text-[var(--accent-primary)]" />
                            <div>
                              <p className="font-bold text-sm text-foreground">{m.title}</p>
                              <p className="text-xs font-mono text-muted-foreground mt-0.5">
                                {m.sections.length} sections · {m.total_xp} XP earned
                              </p>
                            </div>
                          </div>
                          <span className="text-[10px] font-mono font-bold uppercase px-2.5 py-0.5 rounded-none shrink-0 bg-[rgba(var(--accent-primary-rgb),0.1)] text-[var(--accent-primary)] border border-[rgba(var(--accent-primary-rgb),0.2)]">
                            Complete
                          </span>
                        </div>
                      </Link>
                    );
                  } else {
                    const allLabs = m.sections.flatMap((s) => s.labs);
                    const allItems = [
                      ...allLabs.map((l) => ({ id: l.id, type: "lab" })),
                      ...m.sections
                        .filter((s) => s.labs.length === 0)
                        .map((s) => ({ id: s.id, type: "section" })),
                    ];
                    const done = allItems.filter((item) =>
                      item.type === "lab"
                        ? user.completed_labs.includes(item.id)
                        : user.completed_sections.includes(item.id)
                    ).length;
                    const pct = allItems.length > 0 ? Math.round((done / allItems.length) * 100) : 0;

                    return (
                      <Link key={m.id} href={`/modules/${m.id}`} className="block">
                        <div className="matrix-hover-cell flex items-center justify-between px-3 py-3.5 cursor-pointer">
                          <div className="flex items-center gap-3 min-w-0">
                            <div className="w-4 h-4 rounded-none border border-border shrink-0 flex items-center justify-center">
                              <div className="w-1.5 h-1.5 rounded-none bg-muted-foreground/50" />
                            </div>
                            <div className="min-w-0">
                              <p className="font-bold text-sm text-foreground truncate">{m.title}</p>
                              <div className="flex items-center gap-2 mt-1">
                                <div className="w-24 h-1 rounded-none bg-muted overflow-hidden">
                                  <div
                                    className="h-full rounded-none"
                                    style={{
                                      width: `${pct}%`,
                                      backgroundColor: "var(--accent-primary)",
                                    }}
                                  />
                                </div>
                                <span className="text-xs text-muted-foreground font-mono">
                                  {done}/{allItems.length} completed
                                </span>
                              </div>
                            </div>
                          </div>
                          <span className="text-xs font-mono text-muted-foreground shrink-0 ml-3 font-semibold">
                            {pct}%
                          </span>
                        </div>
                      </Link>
                    );
                  }
                })}
              </div>

              {hasLabs && <div className="matrix-line-h bottom-0" />}
            </div>
          )}

          {/* Recent Labs (hidden when empty) */}
          {hasLabs && (
            <div className="p-6 space-y-4">
              <div className="flex items-center justify-between">
                <h2 className="text-base font-semibold tracking-tight text-foreground">
                  Recent Labs
                </h2>
                {user.completed_labs.length > MAX_RECENT_LABS && (
                  <span className="text-xs font-mono text-muted-foreground font-semibold">
                    Showing {MAX_RECENT_LABS} of {user.completed_labs.length}
                  </span>
                )}
              </div>
              <div className="flex flex-wrap gap-2">
                {user.completed_labs.slice(0, MAX_RECENT_LABS).map((labId) => (
                  <SectionBadge key={labId} sectionId={labId} moduleId={labToModule[labId]} />
                ))}
                {user.completed_labs.length > MAX_RECENT_LABS && (
                  <span className="inline-flex items-center px-3 py-1.5 rounded-none border border-border text-xs text-muted-foreground font-bold font-mono">
                    + {user.completed_labs.length - MAX_RECENT_LABS} more
                  </span>
                )}
              </div>
            </div>
          )}
        </div>

        {/* Right Column: Agent Reference & Recent Cohorts */}
        <div className="flex flex-col max-lg:border-t max-lg:border-border/50">
          <div className="relative p-6 space-y-4">
            <div className="flex items-center justify-between gap-2">
              <h2 className="text-base font-semibold tracking-tight text-foreground">
                Agent Reference
              </h2>
              <a
                href={cliDocsUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="text-xs font-mono font-bold flex items-center gap-1.5 hover:opacity-80 text-[var(--accent-primary)]"
              >
                <span>Install Guide</span>
                <ExternalLink className="h-3.5 w-3.5" />
              </a>
            </div>

            {/* One-line CLI Install */}
            <div className="border border-border/60 bg-muted/20 p-2.5 flex items-center justify-between gap-2">
              <code className="text-[11px] font-mono text-foreground truncate">
                {installCommand}
              </code>
              <button
                type="button"
                onClick={handleCopyInstall}
                className="p-1.5 rounded-none border border-border/60 hover:border-[var(--accent-primary)] text-muted-foreground hover:text-foreground transition-colors shrink-0 cursor-pointer"
                title="Copy install command"
                aria-label="Copy install command"
              >
                {copiedInstall ? (
                  <Check className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
                ) : (
                  <Copy className="h-3.5 w-3.5" />
                )}
              </button>
            </div>

            <div className="divide-y divide-border/50 border-t border-border/50 font-mono text-xs">
              {[
                ["tld login", "Authenticate"],
                ["tld sync --all", "Fetch modules & labs"],
                ["tld start <lab-id>", "Start a lab"],
                ["tld check", "Validate & earn XP"],
                ["tld status", "Show active lab"],
              ].map(([cmd, desc]) => (
                <div key={cmd} className="flex items-center justify-between gap-2 py-2.5 px-1">
                  <span className="font-bold" style={{ color: "var(--accent-primary)" }}>
                    {cmd}
                  </span>
                  <span className="text-muted-foreground text-[11px]">{desc}</span>
                </div>
              ))}
            </div>
            {hasCohorts && <div className="matrix-line-h bottom-0 hidden lg:block" />}
          </div>

          {/* Recent Cohorts (hidden when empty) */}
          {hasCohorts && (
            <div className="p-6 space-y-4 max-lg:border-t max-lg:border-border/50">
              <div className="flex items-center justify-between">
                <h2 className="text-base font-semibold tracking-tight text-foreground">
                  Recent Cohorts
                </h2>
                <Link
                  href="/cohorts"
                  className="text-xs font-mono font-bold flex items-center gap-1 hover:opacity-80 text-[var(--accent-primary)]"
                >
                  Browse all <ArrowRight className="h-3 w-3" />
                </Link>
              </div>
              <div className="relative overflow-visible">
                {recentCohorts.map((c, idx) => (
                  <div key={c.id} className="relative py-2">
                    <Link
                      href={`/cohorts/${c.id}?org=${encodeURIComponent(selectedOrg || "tld")}`}
                      className="block"
                    >
                      <div className="matrix-hover-cell px-3 py-3 space-y-1.5 cursor-pointer">
                        <div className="flex items-center justify-between gap-2">
                          <span className="font-bold text-sm text-foreground truncate">
                            {c.name}
                          </span>
                          <span
                            className={`text-[10px] font-mono font-bold px-2 py-0.5 rounded-none uppercase shrink-0 ${
                              c.status === "active"
                                ? "bg-emerald-500/10 text-emerald-500 border border-emerald-500/20"
                                : "bg-muted text-muted-foreground border border-border"
                            }`}
                          >
                            {c.status}
                          </span>
                        </div>
                        <div className="flex items-center gap-1.5 text-[11px] font-mono text-muted-foreground">
                          <Calendar className="h-3 w-3 shrink-0" />
                          <span>
                            {c.starts_at ? new Date(c.starts_at).toLocaleDateString() : "Immediate"} -{" "}
                            {c.ends_at ? new Date(c.ends_at).toLocaleDateString() : "Ongoing"}
                          </span>
                        </div>
                      </div>
                    </Link>
                    {idx < recentCohorts.length - 1 && <div className="matrix-line-h bottom-0" />}
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
