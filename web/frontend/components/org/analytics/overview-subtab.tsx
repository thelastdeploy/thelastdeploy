"use client";

import React, { useMemo, useState } from "react";
import {
  Area,
  AreaChart,
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  Legend,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import { Activity, Award, TrendingUp, Users } from "lucide-react";
import type {
  AnalyticsOverviewResponse,
  AnalyticsTrendsResponse,
  XpAnalyticsResponse,
} from "@/lib/types";
import { DeltaBadge, EmptyChartState, MatrixTooltip } from "./chart-primitives";

interface OverviewSubtabProps {
  analyticsPeriod: string;
  analyticsOverview: AnalyticsOverviewResponse | null;
  analyticsTrends: AnalyticsTrendsResponse | null;
  analyticsXp: XpAnalyticsResponse | null;
}

export function OverviewSubtab({
  analyticsPeriod,
  analyticsOverview,
  analyticsTrends,
  analyticsXp,
}: OverviewSubtabProps) {
  const [xpCumulative, setXpCumulative] = useState(false);

  const activityData = useMemo(() => {
    if (!analyticsTrends) return [];
    const secMap = new Map(analyticsTrends.section_completions.map((p) => [p.date, p.count]));
    return analyticsTrends.lab_completions.map((pt) => ({
      date: pt.date.slice(5),
      Labs: pt.count,
      Sections: secMap.get(pt.date) ?? 0,
    }));
  }, [analyticsTrends]);

  const growthData = useMemo(() => {
    if (!analyticsTrends) return [];
    const activeMap = new Map(
      (analyticsTrends.active_learners || []).map((p) => [p.date, p.count])
    );
    return analyticsTrends.new_learners.map((pt) => ({
      date: pt.date.slice(5),
      "New Learners": pt.count,
      "Active Learners": activeMap.get(pt.date) ?? 0,
    }));
  }, [analyticsTrends]);

  const xpTrendData = useMemo(() => {
    if (!analyticsTrends) return [];
    let running = 0;
    return analyticsTrends.xp_earned.map((pt) => {
      running += pt.xp;
      return {
        date: pt.date.slice(5),
        XP: xpCumulative ? running : pt.xp,
      };
    });
  }, [analyticsTrends, xpCumulative]);

  const funnelData = useMemo(() => {
    if (!analyticsOverview) return [];
    return [
      { stage: "Total Learners", count: analyticsOverview.total_learners, fill: "#64748b" },
      { stage: "Started Content", count: analyticsOverview.learners_started, fill: "#3b82f6" },
      { stage: "Completed ≥1 Lab", count: analyticsOverview.learners_completed_lab, fill: "#10b981" },
      {
        stage: "Completed Module",
        count: analyticsOverview.learners_completed_module ?? 0,
        fill: "#f59e0b",
      },
    ];
  }, [analyticsOverview]);

  const hasActivity = activityData.some((d) => d.Labs > 0 || d.Sections > 0);
  const hasGrowth = growthData.some(
    (d) => d["New Learners"] > 0 || d["Active Learners"] > 0
  );
  const hasXpTrend = xpTrendData.some((d) => d.XP > 0);

  return (
    <div className="space-y-8">
      {/* Executive KPI Matrix: 2 rows of 3 */}
      <div className="relative overflow-visible">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 relative">
          {/* 1. Monthly Active Learners (MAU) */}
          <div className="p-5 relative border-b border-border/60">
            <div className="flex items-center justify-between">
              <span className="text-[11px] font-mono text-muted-foreground font-semibold uppercase tracking-wider">
                Monthly Active Learners
              </span>
              <Activity className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
            </div>
            <p className="text-2xl font-black font-mono text-[var(--accent-primary)] mt-2">
              {analyticsOverview?.mau ?? "—"}
            </p>
            <p className="text-[11px] text-muted-foreground mt-1 font-mono">
              Active in last 30d • {analyticsOverview?.active_learners_in_period ?? 0} active in{" "}
              {analyticsPeriod}
            </p>
            <div className="matrix-line-v right-0 hidden sm:block" />
          </div>

          {/* 2. Learner Activation */}
          <div className="p-5 relative border-b border-border/60">
            <div className="flex items-center justify-between">
              <span className="text-[11px] font-mono text-muted-foreground font-semibold uppercase tracking-wider">
                Learner Activation
              </span>
              <DeltaBadge delta={analyticsOverview?.new_learners_delta_pct} />
            </div>
            <p className="text-2xl font-black font-mono text-foreground mt-2">
              {analyticsOverview
                ? `${analyticsOverview.learners_started} / ${analyticsOverview.total_learners}`
                : "—"}
            </p>
            <p className="text-[11px] text-muted-foreground mt-1 font-mono">
              {analyticsOverview && analyticsOverview.total_learners > 0
                ? `${Math.round(
                    (analyticsOverview.learners_started / analyticsOverview.total_learners) * 100
                  )}% started`
                : "0% started"}{" "}
              • +{analyticsOverview?.new_learners_in_period ?? 0} joined ({analyticsPeriod})
            </p>
            <div className="matrix-line-v right-0 hidden lg:block" />
          </div>

          {/* 3. Labs & Sections Completed */}
          <div className="p-5 relative border-b border-border/60">
            <div className="flex items-center justify-between">
              <span className="text-[11px] font-mono text-muted-foreground font-semibold uppercase tracking-wider">
                Labs Completed
              </span>
              <DeltaBadge delta={analyticsOverview?.lab_completions_delta_pct} />
            </div>
            <p className="text-2xl font-black font-mono text-[var(--accent-primary)] mt-2">
              {analyticsOverview?.total_completed_labs ?? "—"}
            </p>
            <p className="text-[11px] text-muted-foreground mt-1 font-mono">
              +{analyticsOverview?.lab_completions_in_period ?? 0} in {analyticsPeriod} •{" "}
              {analyticsOverview?.total_completed_sections ?? 0} sections total
            </p>
          </div>

          {/* 4. Verified vs Unverified XP */}
          <div className="p-5 relative border-b lg:border-b-0 border-border/60">
            <div className="flex items-center justify-between">
              <span className="text-[11px] font-mono text-muted-foreground font-semibold uppercase tracking-wider">
                Verified XP Awarded
              </span>
              <DeltaBadge delta={analyticsOverview?.xp_earned_delta_pct} />
            </div>
            <p className="text-2xl font-black font-mono text-emerald-500 mt-2">
              {analyticsOverview?.total_verified_xp?.toLocaleString() ?? "—"} XP
            </p>
            <p className="text-[11px] text-muted-foreground mt-1 font-mono">
              +{analyticsOverview?.xp_earned_in_period?.toLocaleString() ?? 0} XP in{" "}
              {analyticsPeriod} •{" "}
              <span className="text-amber-500">
                {analyticsOverview?.total_unverified_xp ?? 0} unverified
              </span>
            </p>
            <div className="matrix-line-v right-0 hidden sm:block" />
          </div>

          {/* 5. Module Completion & Structure */}
          <div className="p-5 relative border-b sm:border-b-0 border-border/60">
            <div className="flex items-center justify-between">
              <span className="text-[11px] font-mono text-muted-foreground font-semibold uppercase tracking-wider">
                Full Module Completions
              </span>
              <Award className="h-3.5 w-3.5 text-amber-500" />
            </div>
            <p className="text-2xl font-black font-mono text-foreground mt-2">
              {analyticsOverview?.learners_completed_module ?? 0}{" "}
              <span className="text-xs font-normal text-muted-foreground">learners</span>
            </p>
            <p className="text-[11px] text-muted-foreground mt-1 font-mono">
              {analyticsOverview?.total_cohorts ?? 0} cohorts •{" "}
              {analyticsOverview?.total_learning_paths ?? 0} paths •{" "}
              {analyticsOverview?.total_modules_available ?? 0} modules
            </p>
            <div className="matrix-line-v right-0 hidden lg:block" />
          </div>

          {/* 6. Inactive Learners (14d+) */}
          <div className="p-5 relative">
            <div className="flex items-center justify-between">
              <span className="text-[11px] font-mono text-muted-foreground font-semibold uppercase tracking-wider">
                Inactive Members (14d+)
              </span>
              <Users className="h-3.5 w-3.5 text-muted-foreground" />
            </div>
            <p className="text-2xl font-black font-mono text-amber-500 mt-2">
              {analyticsOverview?.inactive_learners_14d ?? 0}
            </p>
            <p className="text-[11px] text-muted-foreground mt-1 font-mono">
              {analyticsOverview && analyticsOverview.total_members > 0
                ? `${Math.round(
                    ((analyticsOverview.inactive_learners_14d ?? 0) /
                      analyticsOverview.total_members) *
                      100
                  )}% of ${analyticsOverview.total_members} active members`
                : "No members yet"}
            </p>
          </div>
        </div>
        <div className="matrix-line-h bottom-0" />
      </div>

      {/* Row 1 Charts: User Growth vs Active Learners & Learning Activity */}
      <div className="grid grid-cols-1 lg:grid-cols-2 relative overflow-visible">
        <div className="p-6 relative space-y-4">
          <div className="flex items-center justify-between">
            <div>
              <h3 className="text-sm font-bold text-foreground">
                User Acquisition vs. Active Learners
              </h3>
              <p className="text-xs text-muted-foreground">
                Daily new learner signups compared to active learners ({analyticsPeriod})
              </p>
            </div>
            <Users className="h-4 w-4 text-[var(--accent-primary)]" />
          </div>
          {hasGrowth ? (
            <div className="h-60 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={growthData} margin={{ top: 8, right: 8, left: -20, bottom: 0 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="var(--border)" opacity={0.5} />
                  <XAxis dataKey="date" tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                  <YAxis allowDecimals={false} tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                  <Tooltip content={<MatrixTooltip />} />
                  <Legend wrapperStyle={{ fontSize: "11px", fontFamily: "monospace" }} />
                  <Area
                    type="monotone"
                    dataKey="Active Learners"
                    stroke="#10b981"
                    fill="#10b981"
                    fillOpacity={0.18}
                    strokeWidth={2}
                  />
                  <Area
                    type="monotone"
                    dataKey="New Learners"
                    stroke="#3b82f6"
                    fill="#3b82f6"
                    fillOpacity={0.15}
                    strokeWidth={2}
                  />
                </AreaChart>
              </ResponsiveContainer>
            </div>
          ) : (
            <EmptyChartState message="No signup or active learner activity in this period." />
          )}
          <div className="matrix-line-v right-0 hidden lg:block" />
        </div>

        <div className="p-6 space-y-4">
          <div className="flex items-center justify-between">
            <div>
              <h3 className="text-sm font-bold text-foreground">
                Labs &amp; Sections Completed
              </h3>
              <p className="text-xs text-muted-foreground">
                Daily hands-on lab vs. reading section completions ({analyticsPeriod})
              </p>
            </div>
            <TrendingUp className="h-4 w-4 text-[var(--accent-primary)]" />
          </div>
          {hasActivity ? (
            <div className="h-60 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={activityData} margin={{ top: 8, right: 8, left: -20, bottom: 0 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="var(--border)" opacity={0.5} />
                  <XAxis dataKey="date" tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                  <YAxis allowDecimals={false} tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                  <Tooltip content={<MatrixTooltip />} />
                  <Legend wrapperStyle={{ fontSize: "11px", fontFamily: "monospace" }} />
                  <Bar dataKey="Labs" stackId="a" fill="#10b981" />
                  <Bar dataKey="Sections" stackId="a" fill="#6366f1" />
                </BarChart>
              </ResponsiveContainer>
            </div>
          ) : (
            <EmptyChartState message="No lab or section completions recorded in this period." />
          )}
        </div>
      </div>

      <div className="matrix-line-h" />

      {/* Row 2 Charts: XP Earned Over Time + Learner Activation Funnel + XP Histogram */}
      <div className="grid grid-cols-1 lg:grid-cols-3 relative overflow-visible">
        {/* XP Earned Over Time */}
        <div className="p-6 relative space-y-4">
          <div className="flex items-center justify-between gap-2">
            <div>
              <h3 className="text-sm font-bold text-foreground">XP Earned Over Time</h3>
              <p className="text-xs text-muted-foreground">
                {xpCumulative ? "Cumulative XP" : "Daily XP"} ({analyticsPeriod})
              </p>
            </div>
            <button
              type="button"
              onClick={() => setXpCumulative((v) => !v)}
              className="px-2 py-1 text-[10px] font-mono font-bold border border-border hover:border-foreground/40 text-muted-foreground hover:text-foreground cursor-pointer"
            >
              {xpCumulative ? "Cumulative" : "Daily"}
            </button>
          </div>
          {hasXpTrend ? (
            <div className="h-56 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={xpTrendData} margin={{ top: 8, right: 8, left: -15, bottom: 0 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="var(--border)" opacity={0.5} />
                  <XAxis dataKey="date" tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                  <YAxis tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                  <Tooltip content={<MatrixTooltip unit="XP" />} />
                  <Area
                    type="monotone"
                    dataKey="XP"
                    stroke="#f59e0b"
                    fill="#f59e0b"
                    fillOpacity={0.2}
                    strokeWidth={2}
                  />
                </AreaChart>
              </ResponsiveContainer>
            </div>
          ) : (
            <EmptyChartState message="No XP earned in this period." />
          )}
          <div className="matrix-line-v right-0 hidden lg:block" />
        </div>

        {/* Learner Activation Funnel */}
        <div className="p-6 relative space-y-4">
          <div>
            <h3 className="text-sm font-bold text-foreground">Learner Activation Funnel</h3>
            <p className="text-xs text-muted-foreground">
              Conversion from enrollment to module completion
            </p>
          </div>
          {analyticsOverview && analyticsOverview.total_learners > 0 ? (
            <div className="h-56 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart
                  data={funnelData}
                  layout="vertical"
                  margin={{ top: 4, right: 16, left: 20, bottom: 0 }}
                >
                  <CartesianGrid strokeDasharray="3 3" stroke="var(--border)" opacity={0.5} />
                  <XAxis type="number" allowDecimals={false} tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                  <YAxis
                    type="category"
                    dataKey="stage"
                    width={110}
                    tick={{ fontSize: 10 }}
                    stroke="var(--muted-foreground)"
                  />
                  <Tooltip content={<MatrixTooltip unit="learners" />} />
                  <Bar dataKey="count" name="Learners">
                    {funnelData.map((entry, idx) => (
                      <Cell key={idx} fill={entry.fill} />
                    ))}
                  </Bar>
                </BarChart>
              </ResponsiveContainer>
            </div>
          ) : (
            <EmptyChartState message="No learners enrolled yet." />
          )}
          <div className="matrix-line-v right-0 hidden lg:block" />
        </div>

        {/* XP Distribution Histogram */}
        <div className="p-6 space-y-4">
          <div>
            <h3 className="text-sm font-bold text-foreground">XP Distribution</h3>
            <p className="text-xs text-muted-foreground">
              Avg {analyticsXp?.average_xp ?? 0} • Med {analyticsXp?.median_xp ?? 0} • Max{" "}
              {analyticsXp?.max_xp ?? 0} XP
            </p>
          </div>
          {analyticsXp && analyticsXp.distribution.some((d) => d.learner_count > 0) ? (
            <div className="h-56 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart
                  data={analyticsXp.distribution}
                  margin={{ top: 8, right: 8, left: -20, bottom: 0 }}
                >
                  <CartesianGrid strokeDasharray="3 3" stroke="var(--border)" opacity={0.5} />
                  <XAxis
                    dataKey="range_label"
                    tick={{ fontSize: 9 }}
                    stroke="var(--muted-foreground)"
                  />
                  <YAxis allowDecimals={false} tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                  <Tooltip content={<MatrixTooltip unit="learners" />} />
                  <Bar dataKey="learner_count" name="Learners" fill="#10b981" />
                </BarChart>
              </ResponsiveContainer>
            </div>
          ) : (
            <EmptyChartState message="No XP distribution data yet." />
          )}
        </div>
      </div>
    </div>
  );
}

