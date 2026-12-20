"use client";

import React, { useMemo, useState } from "react";
import { Eye, Search, X } from "lucide-react";
import { api } from "@/lib/api";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { LoadingSpinner } from "@/components/shared/loading-spinner";
import type {
  CohortAnalyticsItem,
  LearnerAnalyticsItem,
  LearnerDetailAnalyticsResponse,
} from "@/lib/types";

interface LearnersSubtabProps {
  orgSlug: string;
  learners: LearnerAnalyticsItem[];
  cohorts: CohortAnalyticsItem[];
  loading: boolean;
}

export function LearnersSubtab({
  orgSlug,
  learners,
  cohorts,
  loading,
}: LearnersSubtabProps) {
  const [search, setSearch] = useState("");
  const [cohortFilter, setCohortFilter] = useState<string>("all");
  const [inactiveOnly, setInactiveOnly] = useState(false);
  const [sortBy, setSortBy] = useState<"xp" | "labs" | "recent">("xp");

  const [detail, setDetail] = useState<LearnerDetailAnalyticsResponse | null>(null);
  const [modalOpen, setModalOpen] = useState(false);
  const [detailLoading, setDetailLoading] = useState(false);

  const openLearnerDetail = async (userId: number) => {
    setModalOpen(true);
    setDetailLoading(true);
    setDetail(null);
    try {
      const data = await api.getOrgAnalyticsLearnerDetail(orgSlug, userId);
      setDetail(data);
    } catch (err) {
      console.error(err);
    } finally {
      setDetailLoading(false);
    }
  };

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    const cutoff14d = Date.now() - 14 * 24 * 60 * 60 * 1000;

    return learners
      .filter((l) => {
        if (
          q &&
          !l.username.toLowerCase().includes(q) &&
          !l.email.toLowerCase().includes(q)
        ) {
          return false;
        }
        if (cohortFilter !== "all" && !l.cohorts.includes(cohortFilter)) {
          return false;
        }
        if (inactiveOnly) {
          if (l.last_active_at && new Date(l.last_active_at).getTime() >= cutoff14d) {
            return false;
          }
        }
        return true;
      })
      .sort((a, b) => {
        if (sortBy === "labs") return b.completed_labs_count - a.completed_labs_count;
        if (sortBy === "recent") {
          const ta = a.last_active_at ? new Date(a.last_active_at).getTime() : 0;
          const tb = b.last_active_at ? new Date(b.last_active_at).getTime() : 0;
          return tb - ta;
        }
        return b.total_xp - a.total_xp;
      });
  }, [learners, search, cohortFilter, inactiveOnly, sortBy]);

  return (
    <div className="space-y-4">
      {/* Filter Bar */}
      <div className="flex flex-col md:flex-row items-stretch md:items-center justify-between gap-3 p-4 bg-card border border-border">
        <div className="relative flex-1 max-w-sm">
          <Search className="h-3.5 w-3.5 text-muted-foreground absolute left-3 top-1/2 -translate-y-1/2" />
          <Input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search username or email..."
            className="pl-8 h-8 rounded-none text-xs"
          />
        </div>

        <div className="flex items-center gap-2 flex-wrap">
          <select
            value={cohortFilter}
            onChange={(e) => setCohortFilter(e.target.value)}
            className="h-8 px-2.5 bg-background border border-border text-xs font-mono rounded-none"
          >
            <option value="all">All Cohorts</option>
            {cohorts.map((c) => (
              <option key={c.cohort_id} value={c.name}>
                {c.name}
              </option>
            ))}
          </select>

          <select
            value={sortBy}
            onChange={(e) => setSortBy(e.target.value as "xp" | "labs" | "recent")}
            className="h-8 px-2.5 bg-background border border-border text-xs font-mono rounded-none"
          >
            <option value="xp">Sort: Highest XP</option>
            <option value="labs">Sort: Most Labs</option>
            <option value="recent">Sort: Most Recent</option>
          </select>

          <button
            type="button"
            onClick={() => setInactiveOnly((v) => !v)}
            className={`h-8 px-3 text-xs font-mono font-bold border transition-colors cursor-pointer ${
              inactiveOnly
                ? "bg-amber-500/15 text-amber-500 border-amber-500/40"
                : "bg-transparent text-muted-foreground border-border hover:text-foreground"
            }`}
          >
            Inactive 14d+
          </button>
        </div>
      </div>

      {/* Learners Table */}
      {loading ? (
        <LoadingSpinner className="py-12" />
      ) : (
        <div className="relative overflow-x-auto border border-border">
          <div className="min-w-[760px]">
            <div className="grid grid-cols-12 gap-3 px-4 py-3 text-muted-foreground font-mono uppercase text-[10px] font-semibold border-b border-border bg-muted/20">
              <div className="col-span-3">Learner</div>
              <div className="col-span-2">Cohorts</div>
              <div className="col-span-1">Labs</div>
              <div className="col-span-2">Sections</div>
              <div className="col-span-2">Verified XP</div>
              <div className="col-span-1">Last Active</div>
              <div className="col-span-1 text-right">Detail</div>
            </div>

            {filtered.length === 0 ? (
              <div className="p-8 text-center text-xs font-mono text-muted-foreground">
                No learners match the current filters.
              </div>
            ) : (
              filtered.map((l) => (
                <div
                  key={l.user_id}
                  className="grid grid-cols-12 gap-3 px-4 py-3 items-center text-xs border-b border-border/50 last:border-b-0 hover:bg-muted/20"
                >
                  <div className="col-span-3 min-w-0">
                    <p className="font-bold text-foreground truncate">{l.username}</p>
                    <p className="text-[10px] text-muted-foreground truncate">{l.email}</p>
                  </div>
                  <div className="col-span-2 text-[11px] font-mono text-muted-foreground truncate">
                    {l.cohorts.length > 0 ? l.cohorts.join(", ") : "—"}
                  </div>
                  <div className="col-span-1 font-mono font-bold text-foreground">
                    {l.completed_labs_count}
                  </div>
                  <div className="col-span-2 font-mono">{l.completed_sections_count}</div>
                  <div className="col-span-2 font-mono font-bold text-emerald-500">
                    {l.verified_xp} XP
                  </div>
                  <div className="col-span-1 font-mono text-[10px] text-muted-foreground">
                    {l.last_active_at
                      ? new Date(l.last_active_at).toLocaleDateString()
                      : "Never"}
                  </div>
                  <div className="col-span-1 text-right">
                    <Button
                      size="sm"
                      variant="ghost"
                      onClick={() => openLearnerDetail(l.user_id)}
                      className="h-7 px-2 rounded-none text-xs cursor-pointer"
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

      {/* Learner Progress Modal */}
      {modalOpen && (
        <div className="fixed inset-0 z-50 bg-black/60 flex items-center justify-center p-4">
          <div className="bg-card border border-border w-full max-w-3xl max-h-[85vh] flex flex-col rounded-none">
            <div className="flex items-center justify-between px-5 py-4 border-b border-border">
              <div>
                <h4 className="text-sm font-bold text-foreground">
                  {detail?.learner.username || "Learner Progress"}
                </h4>
                <p className="text-xs text-muted-foreground font-mono">
                  {detail?.learner.email} • {detail?.learner.verified_xp ?? 0} Verified XP
                </p>
              </div>
              <button
                type="button"
                onClick={() => setModalOpen(false)}
                className="p-1 text-muted-foreground hover:text-foreground cursor-pointer"
              >
                <X className="h-4 w-4" />
              </button>
            </div>

            <div className="p-5 overflow-y-auto space-y-6">
              {detailLoading ? (
                <LoadingSpinner className="py-12" />
              ) : detail ? (
                <>
                  <div className="space-y-2">
                    <h5 className="text-xs font-mono uppercase font-bold text-muted-foreground">
                      Module Progress
                    </h5>
                    <div className="divide-y divide-border/50 border border-border">
                      {detail.module_progress.length === 0 ? (
                        <p className="p-4 text-xs font-mono text-muted-foreground">
                          No module progress yet.
                        </p>
                      ) : (
                        detail.module_progress.map((m) => (
                          <div key={m.module_id} className="p-3 space-y-1.5 text-xs">
                            <div className="flex items-center justify-between">
                              <span className="font-bold text-foreground">{m.title}</span>
                              <span className="font-mono text-[var(--accent-primary)] font-bold">
                                {Math.round(m.percent_complete)}%
                              </span>
                            </div>
                            <div className="h-1.5 w-full bg-muted overflow-hidden">
                              <div
                                className="h-full bg-[var(--accent-primary)]"
                                style={{ width: `${Math.min(100, m.percent_complete)}%` }}
                              />
                            </div>
                            <p className="text-[10px] font-mono text-muted-foreground">
                              Labs: {m.completed_labs}/{m.total_labs} • Sections:{" "}
                              {m.completed_sections}/{m.total_sections}
                            </p>
                          </div>
                        ))
                      )}
                    </div>
                  </div>

                  <div className="space-y-2">
                    <h5 className="text-xs font-mono uppercase font-bold text-muted-foreground">
                      Recent Completed Labs ({detail.completed_labs.length})
                    </h5>
                    <div className="divide-y divide-border/50 border border-border max-h-48 overflow-y-auto">
                      {detail.completed_labs.length === 0 ? (
                        <p className="p-4 text-xs font-mono text-muted-foreground">
                          No labs completed yet.
                        </p>
                      ) : (
                        detail.completed_labs.slice(0, 20).map((lab, idx) => (
                          <div
                            key={`${lab.lab_id}-${idx}`}
                            className="px-3 py-2 flex items-center justify-between text-xs"
                          >
                            <div className="min-w-0">
                              <p className="font-medium text-foreground truncate">{lab.title}</p>
                              <p className="text-[10px] font-mono text-muted-foreground">
                                {lab.module_title || "Module"} •{" "}
                                {new Date(lab.completed_at).toLocaleDateString()}
                              </p>
                            </div>
                            <span className="font-mono font-bold text-emerald-500 shrink-0">
                              +{lab.xp_awarded} XP
                            </span>
                          </div>
                        ))
                      )}
                    </div>
                  </div>
                </>
              ) : (
                <p className="text-xs text-muted-foreground font-mono">
                  Failed to load learner details.
                </p>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

