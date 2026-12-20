"use client";

import React, { useState } from "react";
import {
  Bar,
  BarChart,
  CartesianGrid,
  Legend,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import { Eye, X } from "lucide-react";
import { api } from "@/lib/api";
import { Button } from "@/components/ui/button";
import { LoadingSpinner } from "@/components/shared/loading-spinner";
import type {
  CohortAnalyticsItem,
  CohortDetailAnalyticsResponse,
  PathAnalyticsItem,
  PathDetailAnalyticsResponse,
} from "@/lib/types";
import { EmptyChartState, MatrixTooltip } from "./chart-primitives";

interface CohortsPathsSubtabProps {
  orgSlug: string;
  analyticsCohorts: CohortAnalyticsItem[];
  analyticsPaths: PathAnalyticsItem[];
  pathsLoading: boolean;
}

export function CohortsPathsSubtab({
  orgSlug,
  analyticsCohorts,
  analyticsPaths,
  pathsLoading,
}: CohortsPathsSubtabProps) {
  const [cohortDetail, setCohortDetail] = useState<CohortDetailAnalyticsResponse | null>(null);
  const [cohortModalOpen, setCohortModalOpen] = useState(false);
  const [cohortLoading, setCohortLoading] = useState(false);

  const [pathDetail, setPathDetail] = useState<PathDetailAnalyticsResponse | null>(null);
  const [pathModalOpen, setPathModalOpen] = useState(false);
  const [pathLoading, setPathLoading] = useState(false);

  const openCohortDetail = async (cohortId: number) => {
    setCohortModalOpen(true);
    setCohortLoading(true);
    setCohortDetail(null);
    try {
      const data = await api.getOrgAnalyticsCohortDetail(orgSlug, cohortId);
      setCohortDetail(data);
    } catch (err) {
      console.error(err);
    } finally {
      setCohortLoading(false);
    }
  };

  const openPathDetail = async (pathId: number) => {
    setPathModalOpen(true);
    setPathLoading(true);
    setPathDetail(null);
    try {
      const data = await api.getOrgAnalyticsPathDetail(orgSlug, pathId);
      setPathDetail(data);
    } catch (err) {
      console.error(err);
    } finally {
      setPathLoading(false);
    }
  };

  const cohortChartData = analyticsCohorts.slice(0, 10).map((c) => ({
    name: c.name.length > 16 ? `${c.name.slice(0, 16)}…` : c.name,
    Members: c.member_count,
    Active: c.learners_started,
    "Completed Labs": c.completed_labs,
  }));

  return (
    <div className="space-y-8">
      {/* Cohort Comparison Chart */}
      <div className="space-y-4">
        <div>
          <h3 className="text-sm font-bold text-foreground">Cohort Comparison</h3>
          <p className="text-xs text-muted-foreground">
            Enrolled members, active learners, and lab completions across cohorts
          </p>
        </div>
        {cohortChartData.length > 0 ? (
          <div className="h-64 w-full border border-border p-4 bg-card/30">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={cohortChartData} margin={{ top: 8, right: 12, left: -16, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="var(--border)" opacity={0.5} />
                <XAxis dataKey="name" tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                <YAxis allowDecimals={false} tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                <Tooltip content={<MatrixTooltip />} />
                <Legend wrapperStyle={{ fontSize: "11px", fontFamily: "monospace" }} />
                <Bar dataKey="Members" fill="#64748b" />
                <Bar dataKey="Active" fill="#3b82f6" />
                <Bar dataKey="Completed Labs" fill="#10b981" />
              </BarChart>
            </ResponsiveContainer>
          </div>
        ) : (
          <EmptyChartState message="No cohorts configured in this organization." />
        )}
      </div>

      {/* Cohort Performance Table */}
      <div className="space-y-3">
        <div>
          <h3 className="text-sm font-bold text-foreground">Cohort Performance</h3>
          <p className="text-xs text-muted-foreground">
            Click &ldquo;Inspect&rdquo; to view per-student progress and cohort trend
          </p>
        </div>
        <div className="relative overflow-x-auto border border-border">
          <div className="min-w-[680px]">
            <div className="grid grid-cols-12 gap-3 px-4 py-3 text-muted-foreground font-mono uppercase text-[10px] font-semibold border-b border-border bg-muted/20">
              <div className="col-span-3">Cohort</div>
              <div className="col-span-2">Status</div>
              <div className="col-span-1">Members</div>
              <div className="col-span-2">Active</div>
              <div className="col-span-1">Labs</div>
              <div className="col-span-2">Verified XP</div>
              <div className="col-span-1 text-right">Detail</div>
            </div>
            {analyticsCohorts.length === 0 ? (
              <div className="p-8 text-center text-muted-foreground text-xs font-mono">
                No cohorts configured in this organization.
              </div>
            ) : (
              analyticsCohorts.map((c) => (
                <div
                  key={c.cohort_id}
                  className="grid grid-cols-12 gap-3 px-4 py-3 items-center text-xs border-b border-border/50 last:border-b-0 hover:bg-muted/20"
                >
                  <div className="col-span-3 font-bold text-foreground truncate">{c.name}</div>
                  <div className="col-span-2">
                    <span className="capitalize font-mono px-2 py-0.5 text-[10px] bg-muted font-bold">
                      {c.status}
                    </span>
                  </div>
                  <div className="col-span-1 font-mono">{c.member_count}</div>
                  <div className="col-span-2 font-mono text-[var(--accent-primary)] font-bold">
                    {c.learners_started}
                  </div>
                  <div className="col-span-1 font-mono">{c.completed_labs}</div>
                  <div className="col-span-2 font-mono text-emerald-500 font-bold">
                    {c.total_verified_xp} XP
                  </div>
                  <div className="col-span-1 text-right">
                    <Button
                      size="sm"
                      variant="ghost"
                      onClick={() => openCohortDetail(c.cohort_id)}
                      className="h-7 px-2 rounded-none text-xs gap-1 cursor-pointer"
                    >
                      <Eye className="h-3.5 w-3.5" />
                    </Button>
                  </div>
                </div>
              ))
            )}
          </div>
        </div>
      </div>

      {/* Learning Paths Table */}
      <div className="space-y-3">
        <div>
          <h3 className="text-sm font-bold text-foreground">Learning Paths Engagement</h3>
          <p className="text-xs text-muted-foreground">
            Learner reach and module-by-module completion across learning paths
          </p>
        </div>
        {pathsLoading ? (
          <LoadingSpinner className="py-8" />
        ) : (
          <div className="relative overflow-x-auto border border-border">
            <div className="min-w-[680px]">
              <div className="grid grid-cols-12 gap-3 px-4 py-3 text-muted-foreground font-mono uppercase text-[10px] font-semibold border-b border-border bg-muted/20">
                <div className="col-span-4">Learning Path</div>
                <div className="col-span-2">Visibility</div>
                <div className="col-span-1">Modules</div>
                <div className="col-span-2">Access / Started</div>
                <div className="col-span-2">Completed Labs</div>
                <div className="col-span-1 text-right">Detail</div>
              </div>
              {analyticsPaths.length === 0 ? (
                <div className="p-8 text-center text-muted-foreground text-xs font-mono">
                  No learning paths configured in this organization.
                </div>
              ) : (
                analyticsPaths.map((p) => (
                  <div
                    key={p.path_id}
                    className="grid grid-cols-12 gap-3 px-4 py-3 items-center text-xs border-b border-border/50 last:border-b-0 hover:bg-muted/20"
                  >
                    <div className="col-span-4 font-bold text-foreground truncate">{p.name}</div>
                    <div className="col-span-2">
                      <span className="capitalize font-mono px-2 py-0.5 text-[10px] bg-muted font-bold">
                        {p.visibility}
                      </span>
                    </div>
                    <div className="col-span-1 font-mono">{p.module_count}</div>
                    <div className="col-span-2 font-mono">
                      <span className="text-[var(--accent-primary)] font-bold">
                        {p.learners_with_progress}
                      </span>{" "}
                      / {p.learners_with_access}
                    </div>
                    <div className="col-span-2 font-mono font-bold text-emerald-500">
                      {p.completed_labs}
                    </div>
                    <div className="col-span-1 text-right">
                      <Button
                        size="sm"
                        variant="ghost"
                        onClick={() => openPathDetail(p.path_id)}
                        className="h-7 px-2 rounded-none text-xs gap-1 cursor-pointer"
                      >
                        <Eye className="h-3.5 w-3.5" />
                      </Button>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>
        )}
      </div>

      {/* Cohort Drill-Down Modal */}
      {cohortModalOpen && (
        <div className="fixed inset-0 z-50 bg-black/60 flex items-center justify-center p-4">
          <div className="bg-card border border-border w-full max-w-3xl max-h-[85vh] flex flex-col rounded-none">
            <div className="flex items-center justify-between px-5 py-4 border-b border-border">
              <div>
                <h4 className="text-sm font-bold text-foreground">
                  {cohortDetail?.cohort.name || "Cohort Breakdown"}
                </h4>
                <p className="text-xs text-muted-foreground font-mono">
                  Per-learner progress inside this cohort
                </p>
              </div>
              <button
                type="button"
                onClick={() => setCohortModalOpen(false)}
                className="p-1 text-muted-foreground hover:text-foreground cursor-pointer"
              >
                <X className="h-4 w-4" />
              </button>
            </div>
            <div className="p-5 overflow-y-auto space-y-4">
              {cohortLoading ? (
                <LoadingSpinner className="py-12" />
              ) : cohortDetail ? (
                <>
                  <div className="divide-y divide-border/50 border border-border">
                    <div className="grid grid-cols-12 gap-2 px-3 py-2 text-[10px] font-mono uppercase text-muted-foreground bg-muted/20">
                      <div className="col-span-4">Learner</div>
                      <div className="col-span-2">Labs</div>
                      <div className="col-span-2">Sections</div>
                      <div className="col-span-2">Verified XP</div>
                      <div className="col-span-2 text-right">Last Active</div>
                    </div>
                    {cohortDetail.learners.length === 0 ? (
                      <div className="p-6 text-center text-xs font-mono text-muted-foreground">
                        No learners enrolled in this cohort.
                      </div>
                    ) : (
                      cohortDetail.learners.map((l) => (
                        <div
                          key={l.user_id}
                          className="grid grid-cols-12 gap-2 px-3 py-2.5 text-xs items-center"
                        >
                          <div className="col-span-4 truncate">
                            <p className="font-bold text-foreground truncate">{l.username}</p>
                            <p className="text-[10px] text-muted-foreground truncate">{l.email}</p>
                          </div>
                          <div className="col-span-2 font-mono">{l.completed_labs}</div>
                          <div className="col-span-2 font-mono">{l.completed_sections}</div>
                          <div className="col-span-2 font-mono text-emerald-500 font-bold">
                            {l.verified_xp}
                          </div>
                          <div className="col-span-2 text-right font-mono text-[10px] text-muted-foreground">
                            {l.last_active_at
                              ? new Date(l.last_active_at).toLocaleDateString()
                              : "Never"}
                          </div>
                        </div>
                      ))
                    )}
                  </div>
                </>
              ) : (
                <p className="text-xs text-muted-foreground font-mono">Failed to load cohort.</p>
              )}
            </div>
          </div>
        </div>
      )}

      {/* Path Drill-Down Modal */}
      {pathModalOpen && (
        <div className="fixed inset-0 z-50 bg-black/60 flex items-center justify-center p-4">
          <div className="bg-card border border-border w-full max-w-2xl max-h-[85vh] flex flex-col rounded-none">
            <div className="flex items-center justify-between px-5 py-4 border-b border-border">
              <div>
                <h4 className="text-sm font-bold text-foreground">
                  {pathDetail?.path.name || "Learning Path Modules"}
                </h4>
                <p className="text-xs text-muted-foreground font-mono">
                  Module-by-module completion inside this path
                </p>
              </div>
              <button
                type="button"
                onClick={() => setPathModalOpen(false)}
                className="p-1 text-muted-foreground hover:text-foreground cursor-pointer"
              >
                <X className="h-4 w-4" />
              </button>
            </div>
            <div className="p-5 overflow-y-auto">
              {pathLoading ? (
                <LoadingSpinner className="py-12" />
              ) : pathDetail ? (
                <div className="divide-y divide-border/50 border border-border">
                  {pathDetail.modules.length === 0 ? (
                    <div className="p-6 text-center text-xs font-mono text-muted-foreground">
                      No modules in this path.
                    </div>
                  ) : (
                    pathDetail.modules.map((m) => (
                      <div
                        key={m.module_id}
                        className="px-4 py-3 flex items-center justify-between gap-4 text-xs"
                      >
                        <div>
                          <p className="font-bold text-foreground">{m.title}</p>
                          <p className="text-[10px] font-mono text-muted-foreground">
                            {m.total_labs} labs • {m.total_sections} sections • {m.status}
                          </p>
                        </div>
                        <span className="font-mono font-bold text-[var(--accent-primary)]">
                          {m.completed_labs} completions
                        </span>
                      </div>
                    ))
                  )}
                </div>
              ) : (
                <p className="text-xs text-muted-foreground font-mono">Failed to load path.</p>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

