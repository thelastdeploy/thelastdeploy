// web/frontend/app/cohorts/[cohortId]/page.tsx

"use client";

import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { useParams, useSearchParams } from "next/navigation";
import {
  ArrowLeft,
  ArrowRight,
  BookOpen,
  Calendar,
  ExternalLink,
  GraduationCap,
  Layers,
} from "lucide-react";
import { api } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { useWorkspaceSync } from "@/lib/hooks/use-workspace-sync";
import { LoadingSpinner } from "@/components/shared/loading-spinner";
import { EmptyState } from "@/components/shared/empty-state";
import { Button } from "@/components/ui/button";
import type { CohortResponse, LearningPathResponse, Module } from "@/lib/types";

export default function LearnerCohortDetailPage() {
  const params = useParams();
  const searchParams = useSearchParams();
  const cohortIdParam = (params?.cohortId as string) || "";
  const syncedOrg = useWorkspaceSync() || "tld";
  const orgSlug = searchParams.get("org") || syncedOrg;

  const { user, loading: authLoading } = useAuth();
  const [cohort, setCohort] = useState<CohortResponse | null>(null);
  const [paths, setPaths] = useState<LearningPathResponse[]>([]);
  const [modules, setModules] = useState<Module[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const numericId = Number(cohortIdParam);
    if (Number.isNaN(numericId)) {
      setError("Invalid cohort ID.");
      setLoading(false);
      return;
    }

    setLoading(true);
    setError(null);
    Promise.all([
      api.getCohorts(orgSlug).catch(() => []),
      api.getLearningPaths(orgSlug).catch(() => []),
      api.getModules().catch(() => ({ modules: [] })),
    ])
      .then(([cohortsData, pathsData, modulesData]) => {
        const found = (cohortsData || []).find((c) => c.id === numericId);
        if (!found) {
          setError("Cohort not found or not currently active in this workspace.");
          setCohort(null);
        } else {
          setCohort(found);
        }
        setPaths(pathsData || []);
        const rawList = Array.isArray(modulesData)
          ? modulesData
          : (modulesData as { modules?: Module[] })?.modules || [];
        setModules(rawList);
      })
      .catch((err: any) => setError(err?.message || "Failed to load cohort."))
      .finally(() => setLoading(false));
  }, [user, orgSlug, cohortIdParam]);

  const moduleMap = useMemo(() => {
    const map: Record<string, Module> = {};
    modules.forEach((m) => {
      map[m.id] = m;
    });
    return map;
  }, [modules]);

  const assignedPaths = useMemo(() => {
    if (!cohort) return [];
    const ids = new Set(cohort.learning_paths || []);
    return paths.filter((p) => ids.has(p.id));
  }, [cohort, paths]);

  const cohortProgress = useMemo(() => {
    let totalSections = 0;
    let completedSections = 0;
    const seen = new Set<string>();

    assignedPaths.forEach((lp) => {
      (lp.modules || []).forEach((modId) => {
        if (seen.has(modId)) return;
        seen.add(modId);
        const mod = moduleMap[modId];
        if (!mod) return;
        totalSections += mod.total_sections || 0;
        completedSections += Math.min(mod.completed_sections || 0, mod.total_sections || 0);
      });
    });

    const pct = totalSections > 0 ? Math.round((completedSections / totalSections) * 100) : 0;
    return { totalSections, completedSections, totalModules: seen.size, pct };
  }, [assignedPaths, moduleMap]);

  if (authLoading || loading) {
    return (
      <div className="min-h-[calc(100vh-64px)] flex items-center justify-center">
        <LoadingSpinner />
      </div>
    );
  }

  if (error || !cohort) {
    return (
      <div className="max-w-4xl mx-auto px-4 py-16">
        <EmptyState
          icon={<GraduationCap className="h-8 w-8" />}
          title="Cohort Unavailable"
          description={error || "This cohort could not be found."}
          action={
            <Button variant="outline" size="sm" asChild className="rounded-none text-xs font-bold">
              <Link href="/cohorts">Back to Cohorts</Link>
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
        <div className="max-w-6xl mx-auto px-4 py-8 sm:py-10 space-y-6">
          <Link
            href="/cohorts"
            className="inline-flex items-center gap-1.5 text-xs font-mono text-muted-foreground hover:text-foreground transition-colors"
          >
            <ArrowLeft className="h-3.5 w-3.5" />
            <span>Back to Cohorts</span>
          </Link>

          <div className="flex flex-col lg:flex-row lg:items-start lg:justify-between gap-6">
            <div className="space-y-2.5 max-w-2xl">
              <div className="flex items-center gap-2 flex-wrap">
                <span className="inline-flex items-center gap-1.5 px-2 py-0.5 text-[10px] font-mono uppercase font-bold bg-[var(--accent-primary)]/10 text-[var(--accent-primary)] border border-[var(--accent-primary)]/25">
                  <GraduationCap className="h-3 w-3" /> Cohort
                </span>
                <span className="inline-flex items-center gap-1.5 px-2 py-0.5 text-[10px] font-mono text-muted-foreground bg-muted border border-border">
                  <Calendar className="h-3 w-3" />
                  {cohort.starts_at ? new Date(cohort.starts_at).toLocaleDateString() : "Flexible"} →{" "}
                  {cohort.ends_at ? new Date(cohort.ends_at).toLocaleDateString() : "Ongoing"}
                </span>
              </div>
              <h1 className="text-3xl sm:text-4xl font-black tracking-tight text-foreground">
                {cohort.name}
              </h1>
              <p className="text-sm text-muted-foreground leading-relaxed">
                {cohort.description ||
                  "Progress through your cohort's assigned learning paths and hands-on modules."}
              </p>
            </div>
          </div>

          {/* Cohort Progress Strip */}
          <div className="border border-border bg-card/70 p-4 sm:p-5 space-y-3">
            <div className="flex flex-wrap items-center justify-between gap-4 text-xs font-mono">
              <div className="flex items-center gap-5 flex-wrap">
                <span>
                  <strong className="text-foreground">{assignedPaths.length}</strong> assigned learning paths
                </span>
                <span>
                  <strong className="text-foreground">{cohortProgress.totalModules}</strong> modules
                </span>
                <span>
                  <strong className="text-foreground">{cohortProgress.completedSections}</strong> /{" "}
                  {cohortProgress.totalSections} sections completed
                </span>
              </div>
              <span className="font-bold text-foreground">{cohortProgress.pct}% complete</span>
            </div>
            <div className="h-2 w-full bg-muted overflow-hidden">
              <div
                className="h-full bg-[var(--accent-primary)] transition-all duration-300"
                style={{ width: `${cohortProgress.pct}%` }}
              />
            </div>
          </div>
        </div>
      </div>

      {/* Assigned Learning Paths */}
      <div className="max-w-6xl mx-auto px-4 pt-8 space-y-4">
        <h2 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground">
          Assigned Curricula ({assignedPaths.length})
        </h2>

        {assignedPaths.length === 0 ? (
          <EmptyState
            icon={<BookOpen className="h-7 w-7" />}
            title="No Learning Paths Assigned Yet"
            description="Your instructor hasn't assigned any active learning paths to this cohort yet."
          />
        ) : (
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            {assignedPaths.map((lp) => {
              const pathMods = lp.modules || [];
              let pathTotalSec = 0;
              let pathCompSec = 0;
              pathMods.forEach((modId) => {
                const mod = moduleMap[modId];
                if (!mod) return;
                pathTotalSec += mod.total_sections || 0;
                pathCompSec += Math.min(mod.completed_sections || 0, mod.total_sections || 0);
              });
              const pathPct = pathTotalSec > 0 ? Math.round((pathCompSec / pathTotalSec) * 100) : 0;

              return (
                <Link
                  key={lp.id}
                  href={`/paths/${lp.id}?org=${encodeURIComponent(orgSlug)}`}
                  className="matrix-hover-cell border border-border bg-card p-6 flex flex-col justify-between gap-5 cursor-pointer group"
                >
                  <div className="space-y-4">
                    <div className="flex items-start justify-between gap-3">
                      <div className="flex items-center gap-3">
                        <div className="h-9 w-9 border border-[var(--accent-primary)]/30 bg-[var(--accent-primary)]/10 text-[var(--accent-primary)] flex items-center justify-center shrink-0">
                          <Layers className="h-4 w-4" />
                        </div>
                        <div>
                          <h3 className="text-base font-bold text-foreground group-hover:text-[var(--accent-primary)] transition-colors">
                            {lp.name}
                          </h3>
                          <p className="text-[11px] font-mono text-muted-foreground">
                            {pathMods.length} {pathMods.length === 1 ? "module" : "modules"} • {pathPct}% complete
                          </p>
                        </div>
                      </div>
                      <ArrowRight className="h-4 w-4 text-muted-foreground group-hover:text-[var(--accent-primary)] transition-colors shrink-0 mt-1" />
                    </div>

                    {lp.description && (
                      <p className="text-xs text-muted-foreground leading-relaxed line-clamp-2">
                        {lp.description}
                      </p>
                    )}

                    <div className="h-1.5 w-full bg-muted overflow-hidden">
                      <div
                        className="h-full bg-[var(--accent-primary)] transition-all duration-300"
                        style={{ width: `${pathPct}%` }}
                      />
                    </div>
                  </div>
                </Link>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}

