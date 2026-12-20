"use client";

import React, { useEffect, useState } from "react";
import { Download } from "lucide-react";
import { api } from "@/lib/api";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { PeriodSelector } from "@/components/shared/period-selector";
import type {
  AnalyticsOverviewResponse,
  AnalyticsTrendsResponse,
  CohortAnalyticsItem,
  ContentAnalyticsResponse,
  LearnerAnalyticsItem,
  PathAnalyticsItem,
  XpAnalyticsResponse,
} from "@/lib/types";
import { OverviewSubtab } from "@/components/org/analytics/overview-subtab";
import { ContentSubtab } from "@/components/org/analytics/content-subtab";
import { CohortsPathsSubtab } from "@/components/org/analytics/cohorts-paths-subtab";
import { LearnersSubtab } from "@/components/org/analytics/learners-subtab";

type AnalyticsSubtab = "overview" | "content" | "cohorts" | "learners";

interface OrgAnalyticsTabProps {
  orgSlug: string;
  analyticsPeriod: string;
  analyticsLoading: boolean;
  exportLoading: string | null;
  analyticsOverview: AnalyticsOverviewResponse | null;
  analyticsTrends: AnalyticsTrendsResponse | null;
  analyticsCohorts: CohortAnalyticsItem[];
  analyticsContent: ContentAnalyticsResponse | null;
  analyticsXp: XpAnalyticsResponse | null;
  canExport?: boolean;
  onChangePeriod: (period: string, startDate?: string, endDate?: string) => void;
  onRefresh: () => void;
  onExport: (type: "learners" | "activity" | "cohorts" | "content") => void;
}

export function OrgAnalyticsTab({
  orgSlug,
  analyticsPeriod,
  analyticsLoading,
  exportLoading,
  analyticsOverview,
  analyticsTrends,
  analyticsCohorts,
  analyticsContent,
  analyticsXp,
  canExport = false,
  onChangePeriod,
  onRefresh,
  onExport,
}: OrgAnalyticsTabProps) {
  const [subtab, setSubtab] = useState<AnalyticsSubtab>("overview");
  const [showCustomRange, setShowCustomRange] = useState(false);
  const [customStart, setCustomStart] = useState("");
  const [customEnd, setCustomEnd] = useState("");

  const [paths, setPaths] = useState<PathAnalyticsItem[]>([]);
  const [pathsLoaded, setPathsLoaded] = useState(false);
  const [pathsLoading, setPathsLoading] = useState(false);

  const [learners, setLearners] = useState<LearnerAnalyticsItem[]>([]);
  const [learnersLoaded, setLearnersLoaded] = useState(false);
  const [learnersLoading, setLearnersLoading] = useState(false);

  useEffect(() => {
    setPathsLoaded(false);
    setLearnersLoaded(false);
  }, [orgSlug]);

  useEffect(() => {
    if (subtab === "cohorts" && !pathsLoaded) {
      setPathsLoading(true);
      api
        .getOrgAnalyticsPaths(orgSlug)
        .then((data) => {
          setPaths(data);
          setPathsLoaded(true);
        })
        .catch(() => {})
        .finally(() => setPathsLoading(false));
    }
    if (subtab === "learners" && !learnersLoaded) {
      setLearnersLoading(true);
      api
        .getOrgAnalyticsLearners(orgSlug)
        .then((data) => {
          setLearners(data);
          setLearnersLoaded(true);
        })
        .catch(() => {})
        .finally(() => setLearnersLoading(false));
    }
  }, [subtab, orgSlug, pathsLoaded, learnersLoaded]);

  const handleApplyCustomRange = () => {
    if (!customStart || !customEnd) return;
    onChangePeriod("custom", new Date(customStart).toISOString(), new Date(customEnd).toISOString());
  };

  return (
    <div className="space-y-6">
      {/* Control Bar: Period + Custom Range + Exports */}
      <div className="flex flex-col gap-3 p-4 rounded-none bg-card border border-border">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
          <div className="flex items-center gap-2 flex-wrap">
            <PeriodSelector
              value={analyticsPeriod}
              onChange={(p) => {
                setShowCustomRange(false);
                onChangePeriod(p);
              }}
              onRefresh={onRefresh}
              loading={analyticsLoading}
            />
            <button
              type="button"
              onClick={() => setShowCustomRange((v) => !v)}
              className={`h-8 px-3 text-xs font-bold rounded-none border transition-all cursor-pointer ${
                analyticsPeriod === "custom" || showCustomRange
                  ? "bg-[var(--accent-primary)]/10 text-[var(--accent-primary)] border-[var(--accent-primary)]"
                  : "bg-transparent text-muted-foreground border-border hover:text-foreground"
              }`}
            >
              Custom
            </button>
          </div>

          {canExport && (
            <div className="flex items-center gap-2 flex-wrap">
              <span className="text-xs font-bold text-muted-foreground uppercase tracking-wider font-mono mr-1">
                Export:
              </span>
              {(["learners", "activity", "cohorts", "content"] as const).map((expType) => (
                <Button
                  key={expType}
                  size="sm"
                  variant="outline"
                  onClick={() => onExport(expType)}
                  disabled={exportLoading === expType}
                  className="h-8 px-2.5 rounded-none border-border text-xs font-semibold gap-1.5 cursor-pointer"
                >
                  <Download className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
                  <span className="capitalize">{expType}</span>
                </Button>
              ))}
            </div>
          )}
        </div>

        {showCustomRange && (
          <div className="flex flex-wrap items-center gap-2 pt-2 border-t border-border/60">
            <span className="text-[11px] font-mono text-muted-foreground">From:</span>
            <Input
              type="date"
              value={customStart}
              onChange={(e) => setCustomStart(e.target.value)}
              className="h-8 w-40 rounded-none text-xs font-mono"
            />
            <span className="text-[11px] font-mono text-muted-foreground">To:</span>
            <Input
              type="date"
              value={customEnd}
              onChange={(e) => setCustomEnd(e.target.value)}
              className="h-8 w-40 rounded-none text-xs font-mono"
            />
            <Button
              size="sm"
              onClick={handleApplyCustomRange}
              disabled={!customStart || !customEnd || analyticsLoading}
              className="h-8 rounded-none bg-[var(--accent-primary)] text-white dark:text-black text-xs font-bold cursor-pointer"
            >
              Apply Range
            </Button>
          </div>
        )}
      </div>

      {/* Sub-tab Switcher */}
      <div className="flex items-center border-b border-border overflow-x-auto">
        {(
          [
            { key: "overview", label: "Overview & Growth" },
            { key: "content", label: "Content & Topics" },
            { key: "cohorts", label: "Cohorts & Paths" },
            { key: "learners", label: "Learners" },
          ] as const
        ).map((tab) => {
          const active = subtab === tab.key;
          return (
            <button
              key={tab.key}
              type="button"
              onClick={() => setSubtab(tab.key)}
              className={`-mb-px px-4 py-2.5 text-xs font-mono font-bold uppercase tracking-wider border-b-2 transition-colors cursor-pointer whitespace-nowrap ${
                active
                  ? "border-[var(--accent-primary)] text-[var(--accent-primary)]"
                  : "border-transparent text-muted-foreground hover:text-foreground"
              }`}
            >
              {tab.label}
            </button>
          );
        })}
      </div>

      {subtab === "overview" && (
        <OverviewSubtab
          analyticsPeriod={analyticsPeriod}
          analyticsOverview={analyticsOverview}
          analyticsTrends={analyticsTrends}
          analyticsXp={analyticsXp}
        />
      )}

      {subtab === "content" && <ContentSubtab analyticsContent={analyticsContent} />}

      {subtab === "cohorts" && (
        <CohortsPathsSubtab
          orgSlug={orgSlug}
          analyticsCohorts={analyticsCohorts}
          analyticsPaths={paths}
          pathsLoading={pathsLoading}
        />
      )}

      {subtab === "learners" && (
        <LearnersSubtab
          orgSlug={orgSlug}
          learners={learners}
          cohorts={analyticsCohorts}
          loading={learnersLoading}
        />
      )}
    </div>
  );
}
