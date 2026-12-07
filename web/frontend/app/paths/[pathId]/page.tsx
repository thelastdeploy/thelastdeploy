// web/frontend/app/paths/[pathId]/page.tsx

"use client";

import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { useParams, useSearchParams } from "next/navigation";
import {
  ArrowLeft,
  ArrowRight,
  BookOpen,
  CheckCircle2,
  Circle,
  Clock,
  Layers,
  Play,
  ShieldAlert,
  Sparkles,
} from "lucide-react";
import { api } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { useWorkspaceSync } from "@/lib/hooks/use-workspace-sync";
import { usePortalAccess } from "@/lib/hooks/use-portal-access";
import { LoadingSpinner } from "@/components/shared/loading-spinner";
import { AccessRestricted } from "@/components/shared/access-restricted";
import { EmptyState } from "@/components/shared/empty-state";
import { Button } from "@/components/ui/button";
import type { LearningPathResponse, Module } from "@/lib/types";

export default function LearnerPathDetailPage() {
  const params = useParams();
  const searchParams = useSearchParams();
  const pathIdParam = (params?.pathId as string) || "";
  const syncedOrg = useWorkspaceSync() || "tld";
  const orgSlug = searchParams.get("org") || syncedOrg;
  const { allowed, checking } = usePortalAccess("portal.paths.view", orgSlug);

  const { user, loading: authLoading } = useAuth();
  const [path, setPath] = useState<LearningPathResponse | null>(null);
  const [modules, setModules] = useState<Module[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    setLoading(true);
    setError(null);
    Promise.all([
      api.getLearningPaths(orgSlug).catch(() => []),
      api.getModules().catch(() => ({ modules: [] })),
    ])
      .then(([pathsData, modulesData]) => {
        const numericId = Number(pathIdParam);
        const found = (pathsData || []).find(
          (p) => (!Number.isNaN(numericId) && p.id === numericId) || p.slug === pathIdParam
        );
        if (!found) {
          setError("Learning path not found or not available in this workspace.");
          setPath(null);
        } else {
          setPath(found);
        }
        const rawList = Array.isArray(modulesData)
          ? modulesData
          : (modulesData as { modules?: Module[] })?.modules || [];
        setModules(rawList);
      })
      .catch((err: any) => setError(err?.message || "Failed to load learning path."))
      .finally(() => setLoading(false));
  }, [user, orgSlug, pathIdParam]);

  const moduleMap = useMemo(() => {
    const map: Record<string, Module> = {};
    modules.forEach((m) => {
      map[m.id] = m;
    });
    return map;
  }, [modules]);

  const orderedModules = useMemo(
    () =>
      (path?.modules || []).map((modId, idx) => ({
        order: idx + 1,
        modId,
        mod: moduleMap[modId] || null,
      })),
    [path, moduleMap]
  );

  const stats = useMemo(() => {
    let totalSections = 0;
    let completedSections = 0;
    let completedModules = 0;
    let totalXp = 0;

    orderedModules.forEach(({ mod }) => {
      if (!mod) return;
      totalSections += mod.total_sections || 0;
      completedSections += Math.min(mod.completed_sections || 0, mod.total_sections || 0);
      totalXp += mod.total_xp || 0;
      if ((mod.total_sections || 0) > 0 && (mod.completed_sections || 0) >= mod.total_sections) {
        completedModules += 1;
      }
    });

    const pct = totalSections > 0 ? Math.round((completedSections / totalSections) * 100) : 0;
    const nextModule =
      orderedModules.find(
        ({ mod }) =>
          mod && ((mod.total_sections || 0) === 0 || (mod.completed_sections || 0) < mod.total_sections)
      ) || orderedModules[0];

    return { totalSections, completedSections, completedModules, totalXp, pct, nextModule };
  }, [orderedModules]);

  if (authLoading || checking || loading) {
    return (
      <div className="min-h-[calc(100vh-64px)] flex items-center justify-center">
        <LoadingSpinner />
      </div>
    );
  }

  if (!allowed) {
    return (
      <AccessRestricted
        title="Learning Paths Access Restricted"
        message="Your role in this organization does not include permission to access Learning Paths."
        backHref="/dashboard"
        backLabel="Return to Dashboard"
        icon={<ShieldAlert className="h-7 w-7 text-destructive" />}
      />
    );
  }

  if (error || !path) {
    return (
      <div className="max-w-4xl mx-auto px-4 py-16">
        <EmptyState
          icon={<BookOpen className="h-8 w-8" />}
          title="Learning Path Unavailable"
          description={error || "This learning path could not be found."}
          action={
            <Button variant="outline" size="sm" asChild className="rounded-none text-xs font-bold">
              <Link href="/paths">Back to Learning Paths</Link>
            </Button>
          }
        />
      </div>
    );
  }

  return (
    <div className="min-h-[calc(100vh-64px)] pb-14">
      {/* Hero Banner */}
      <div className="border-b border-border bg-card/30">
        <div className="max-w-7xl mx-auto px-4 py-10 space-y-6">
          <Link
            href="/paths"
            className="inline-flex items-center gap-1.5 text-xs font-mono text-muted-foreground hover:text-foreground transition-colors"
          >
            <ArrowLeft className="h-3.5 w-3.5" />
            <span>Back to Learning Paths</span>
          </Link>

          <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-6">
            <div className="space-y-2.5 max-w-2xl">
              <div className="flex items-center gap-2 flex-wrap">
                <span className="inline-flex items-center gap-1.5 px-2 py-0.5 text-[10px] font-mono uppercase font-bold bg-[var(--accent-primary)]/10 text-[var(--accent-primary)]">
                  <Layers className="h-3 w-3" /> Learning Path
                </span>
                <span className="px-2 py-0.5 text-[10px] font-mono uppercase font-bold bg-muted text-muted-foreground">
                  {path.visibility}
                </span>
              </div>
              <h1 className="text-3xl sm:text-4xl font-black tracking-tight text-foreground">
                {path.name}
              </h1>
              <p className="text-sm text-muted-foreground leading-relaxed">
                {path.description ||
                  "Follow the ordered modules below to build hands-on mastery step by step."}
              </p>
            </div>

            {stats.nextModule && (
              <Button
                asChild
                className="rounded-none bg-[var(--accent-primary)] text-white dark:text-black hover:opacity-90 font-bold text-xs h-10 px-5 shrink-0 gap-2"
              >
                <Link href={`/modules/${stats.nextModule.modId}`}>
                  <Play className="h-3.5 w-3.5" />
                  <span>
                    {stats.completedSections > 0 ? "Continue Learning" : "Start Learning Path"}
                  </span>
                </Link>
              </Button>
            )}
          </div>

          {/* Open Progress Summary Strip */}
          <div className="pt-4 border-t border-border/50 space-y-2.5">
            <div className="flex flex-wrap items-center justify-between gap-4 text-xs font-mono">
              <div className="flex items-center gap-5 flex-wrap text-muted-foreground">
                <span>
                  <strong className="text-foreground">{stats.completedModules}</strong> /{" "}
                  {orderedModules.length} modules completed
                </span>
                <span>
                  <strong className="text-foreground">{stats.completedSections}</strong> /{" "}
                  {stats.totalSections} sections
                </span>
                {stats.totalXp > 0 && (
                  <span className="inline-flex items-center gap-1 text-[var(--accent-primary)] font-bold">
                    <Sparkles className="h-3.5 w-3.5" /> {stats.totalXp} total XP
                  </span>
                )}
              </div>
              <span className="font-bold text-foreground">{stats.pct}% complete</span>
            </div>
            <div className="h-1.5 w-full bg-muted overflow-hidden">
              <div
                className="h-full bg-[var(--accent-primary)] transition-all duration-300"
                style={{ width: `${stats.pct}%` }}
              />
            </div>
          </div>
        </div>
      </div>

      {/* Ordered Module Roadmap - Open Matrix List */}
      <div className="max-w-7xl mx-auto px-4 pt-8 space-y-4">
        <h2 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground">
          Curriculum Roadmap ({orderedModules.length} Modules)
        </h2>

        {orderedModules.length === 0 ? (
          <EmptyState
            icon={<Layers className="h-7 w-7" />}
            title="No Modules Assigned"
            description="This learning path does not have any modules yet."
          />
        ) : (
          <div className="relative overflow-visible">
            {orderedModules.map(({ order, modId, mod }, idx) => {
              const totalSec = mod?.total_sections || 0;
              const compSec = Math.min(mod?.completed_sections || 0, totalSec);
              const isDone = totalSec > 0 && compSec >= totalSec;
              const inProgress = !isDone && compSec > 0;
              const modPct = totalSec > 0 ? Math.round((compSec / totalSec) * 100) : 0;
              const isLast = idx === orderedModules.length - 1;

              return (
                <div key={modId} className="relative py-2">
                  <Link
                    href={`/modules/${modId}`}
                    className="matrix-hover-cell block p-5 transition-colors group cursor-pointer"
                  >
                    <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                      <div className="flex items-start gap-4 min-w-0">
                        <div
                          className={`h-9 w-9 flex items-center justify-center font-mono text-xs font-bold shrink-0 ${
                            isDone
                              ? "bg-emerald-500/10 text-emerald-500"
                              : inProgress
                                ? "bg-[var(--accent-primary)]/10 text-[var(--accent-primary)]"
                                : "bg-muted/60 text-muted-foreground"
                          }`}
                        >
                          {isDone ? <CheckCircle2 className="h-4 w-4" /> : order}
                        </div>

                        <div className="min-w-0 space-y-1">
                          <div className="flex items-center gap-2 flex-wrap">
                            <h3 className="text-sm font-bold text-foreground group-hover:text-[var(--accent-primary)] transition-colors">
                              {mod?.title || modId}
                            </h3>
                            {mod?.difficulty && (
                              <span className="text-[10px] font-mono uppercase px-1.5 py-0.5 bg-muted text-muted-foreground">
                                {mod.difficulty}
                              </span>
                            )}
                            {isDone ? (
                              <span className="text-[10px] font-mono uppercase px-1.5 py-0.5 bg-emerald-500/10 text-emerald-500 font-bold">
                                Completed
                              </span>
                            ) : inProgress ? (
                              <span className="text-[10px] font-mono uppercase px-1.5 py-0.5 bg-[var(--accent-primary)]/10 text-[var(--accent-primary)] font-bold">
                                In Progress
                              </span>
                            ) : null}
                          </div>

                          {mod?.description && (
                            <p className="text-xs text-muted-foreground line-clamp-2">
                              {mod.description}
                            </p>
                          )}

                          <div className="flex items-center gap-4 pt-1 text-[11px] font-mono text-muted-foreground">
                            <span className="inline-flex items-center gap-1">
                              <Circle className="h-2.5 w-2.5" />
                              {compSec} / {totalSec} sections
                            </span>
                            {mod?.estimated_minutes ? (
                              <span className="inline-flex items-center gap-1">
                                <Clock className="h-3 w-3" /> {mod.estimated_minutes} min
                              </span>
                            ) : null}
                            {mod?.total_xp ? <span>{mod.total_xp} XP</span> : null}
                          </div>
                        </div>
                      </div>

                      <div className="flex items-center gap-3 shrink-0 sm:pl-4">
                        {totalSec > 0 && (
                          <span className="text-xs font-mono font-bold text-muted-foreground">
                            {modPct}%
                          </span>
                        )}
                        <ArrowRight className="h-4 w-4 text-muted-foreground group-hover:text-[var(--accent-primary)] transition-colors" />
                      </div>
                    </div>
                  </Link>
                  {!isLast && <div className="matrix-line-h bottom-0" />}
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}

