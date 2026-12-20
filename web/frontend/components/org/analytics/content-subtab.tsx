"use client";

import React from "react";
import {
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import type { ContentAnalyticsResponse } from "@/lib/types";
import { EmptyChartState, MatrixTooltip } from "./chart-primitives";

interface ContentSubtabProps {
  analyticsContent: ContentAnalyticsResponse | null;
}

const DIFF_COLORS: Record<string, string> = {
  beginner: "#10b981",
  intermediate: "#3b82f6",
  advanced: "#f59e0b",
  unspecified: "#64748b",
};

export function ContentSubtab({ analyticsContent }: ContentSubtabProps) {
  if (!analyticsContent) {
    return <EmptyChartState message="Content analytics are not available yet." />;
  }

  const topics = (analyticsContent.by_topic || []).map((t) => ({
    topic: t.topic.toUpperCase(),
    Completions: t.completions_count,
    Learners: t.distinct_learners_count,
    Modules: t.modules_count,
  }));

  const difficulties = (analyticsContent.by_difficulty || []).map((d) => ({
    name: d.difficulty.charAt(0).toUpperCase() + d.difficulty.slice(1),
    value: d.completions_count,
    modules: d.modules_count,
    fill: DIFF_COLORS[d.difficulty] || "#64748b",
  }));

  const topModules = analyticsContent.most_completed_modules
    .filter((m) => m.completions_count > 0)
    .slice(0, 6);

  const dropoffModules = [...analyticsContent.least_completed_modules]
    .sort((a, b) => (a.completion_rate_pct ?? 0) - (b.completion_rate_pct ?? 0))
    .slice(0, 6);

  return (
    <div className="space-y-8">
      {/* Row 1: Completions by Topic & Difficulty */}
      <div className="grid grid-cols-1 lg:grid-cols-3 relative overflow-visible">
        <div className="lg:col-span-2 p-6 relative space-y-4">
          <div>
            <h3 className="text-sm font-bold text-foreground">Completions by Topic</h3>
            <p className="text-xs text-muted-foreground">
              Lab completions &amp; distinct learners across curriculum topics
            </p>
          </div>
          {topics.some((t) => t.Completions > 0) ? (
            <div className="h-60 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={topics} margin={{ top: 8, right: 12, left: -16, bottom: 0 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="var(--border)" opacity={0.5} />
                  <XAxis dataKey="topic" tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                  <YAxis allowDecimals={false} tick={{ fontSize: 10 }} stroke="var(--muted-foreground)" />
                  <Tooltip content={<MatrixTooltip />} />
                  <Bar dataKey="Completions" fill="#10b981" />
                  <Bar dataKey="Learners" fill="#3b82f6" />
                </BarChart>
              </ResponsiveContainer>
            </div>
          ) : (
            <EmptyChartState message="No topic completion data recorded yet." />
          )}
          <div className="matrix-line-v right-0 hidden lg:block" />
        </div>

        <div className="p-6 space-y-4">
          <div>
            <h3 className="text-sm font-bold text-foreground">Completions by Difficulty</h3>
            <p className="text-xs text-muted-foreground">
              Share of lab completions across module difficulty levels
            </p>
          </div>
          {difficulties.some((d) => d.value > 0) ? (
            <div className="h-60 w-full flex flex-col items-center">
              <ResponsiveContainer width="100%" height="80%">
                <PieChart>
                  <Pie
                    data={difficulties.filter((d) => d.value > 0)}
                    dataKey="value"
                    nameKey="name"
                    innerRadius={45}
                    outerRadius={75}
                    paddingAngle={2}
                  >
                    {difficulties
                      .filter((d) => d.value > 0)
                      .map((entry, idx) => (
                        <Cell key={idx} fill={entry.fill} />
                      ))}
                  </Pie>
                  <Tooltip content={<MatrixTooltip unit="completions" />} />
                </PieChart>
              </ResponsiveContainer>
              <div className="flex flex-wrap items-center justify-center gap-3 text-[11px] font-mono">
                {difficulties.map((d) => (
                  <span key={d.name} className="flex items-center gap-1.5 text-muted-foreground">
                    <span className="w-2 h-2 inline-block" style={{ backgroundColor: d.fill }} />
                    {d.name}: <strong className="text-foreground">{d.value}</strong>
                  </span>
                ))}
              </div>
            </div>
          ) : (
            <EmptyChartState message="No difficulty breakdown available yet." />
          )}
        </div>
      </div>

      <div className="matrix-line-h" />

      {/* Row 2: Top Modules vs Least Completed / Drop-Off */}
      <div className="grid grid-cols-1 lg:grid-cols-2 relative overflow-visible">
        <div className="p-6 relative space-y-4">
          <div>
            <h3 className="text-sm font-bold text-foreground">Most Completed Modules</h3>
            <p className="text-xs text-muted-foreground">
              Highest-engagement modules with full completion rate
            </p>
          </div>
          {topModules.length > 0 ? (
            <div className="divide-y divide-border/50">
              {topModules.map((m) => (
                <div key={m.id} className="py-3 flex items-center justify-between gap-4 text-xs">
                  <div className="min-w-0">
                    <p className="font-bold text-foreground truncate">{m.title}</p>
                    <p className="text-[10px] font-mono text-muted-foreground">
                      {m.is_tld_owned ? "TLD Core" : "Custom Org"} • {m.distinct_learners_count}{" "}
                      learners • {m.completion_rate_pct ?? 0}% finished all {m.total_labs ?? 0} labs
                    </p>
                  </div>
                  <span className="font-mono font-bold text-[var(--accent-primary)] shrink-0">
                    {m.completions_count} labs
                  </span>
                </div>
              ))}
            </div>
          ) : (
            <EmptyChartState message="No module completions recorded yet." />
          )}
          <div className="matrix-line-v right-0 hidden lg:block" />
        </div>

        <div className="p-6 space-y-4">
          <div>
            <h3 className="text-sm font-bold text-foreground">
              Lowest Completion / Drop-Off Modules
            </h3>
            <p className="text-xs text-muted-foreground">
              Available modules with fewest completions or lowest finish rate
            </p>
          </div>
          {dropoffModules.length > 0 ? (
            <div className="divide-y divide-border/50">
              {dropoffModules.map((m) => (
                <div key={m.id} className="py-3 flex items-center justify-between gap-4 text-xs">
                  <div className="min-w-0">
                    <p className="font-bold text-foreground truncate">{m.title}</p>
                    <p className="text-[10px] font-mono text-muted-foreground">
                      {m.distinct_learners_count} started • {m.completion_rate_pct ?? 0}% full
                      completion
                    </p>
                  </div>
                  <span className="font-mono font-bold text-amber-500 shrink-0">
                    {m.completions_count} labs
                  </span>
                </div>
              ))}
            </div>
          ) : (
            <EmptyChartState message="No modules in catalog." />
          )}
        </div>
      </div>

      <div className="matrix-line-h" />

      {/* Row 3: Top Labs, Top Sections & Catalog Verification Split */}
      <div className="grid grid-cols-1 lg:grid-cols-3 relative overflow-visible">
        <div className="p-6 relative space-y-3">
          <h3 className="text-sm font-bold text-foreground">Top Completed Labs</h3>
          {analyticsContent.most_completed_labs.length > 0 ? (
            <div className="divide-y divide-border/40 text-xs">
              {analyticsContent.most_completed_labs.slice(0, 6).map((l) => (
                <div key={l.id} className="py-2 flex items-center justify-between gap-2">
                  <span className="font-medium text-foreground truncate">{l.title}</span>
                  <span className="font-mono font-bold text-emerald-500 shrink-0">
                    {l.completions_count}
                  </span>
                </div>
              ))}
            </div>
          ) : (
            <p className="text-xs font-mono text-muted-foreground py-4">No lab completions yet.</p>
          )}
          <div className="matrix-line-v right-0 hidden lg:block" />
        </div>

        <div className="p-6 relative space-y-3">
          <h3 className="text-sm font-bold text-foreground">Top Reading Sections</h3>
          {analyticsContent.most_completed_sections.length > 0 ? (
            <div className="divide-y divide-border/40 text-xs">
              {analyticsContent.most_completed_sections.slice(0, 6).map((s) => (
                <div key={s.id} className="py-2 flex items-center justify-between gap-2">
                  <span className="font-medium text-foreground truncate">{s.title}</span>
                  <span className="font-mono font-bold text-indigo-400 shrink-0">
                    {s.completions_count}
                  </span>
                </div>
              ))}
            </div>
          ) : (
            <p className="text-xs font-mono text-muted-foreground py-4">
              No section completions yet.
            </p>
          )}
          <div className="matrix-line-v right-0 hidden lg:block" />
        </div>

        <div className="p-6 space-y-3">
          <h3 className="text-sm font-bold text-foreground">Catalog Verification &amp; Ownership</h3>
          <div className="divide-y divide-border/40 text-xs">
            <div className="flex justify-between py-2">
              <span className="text-muted-foreground">Verified Modules</span>
              <span className="font-mono font-bold text-emerald-500">
                {analyticsContent.verified_modules_count}
              </span>
            </div>
            <div className="flex justify-between py-2">
              <span className="text-muted-foreground">Custom / Unverified Modules</span>
              <span className="font-mono font-bold text-amber-500">
                {analyticsContent.unverified_modules_count}
              </span>
            </div>
            <div className="flex justify-between py-2">
              <span className="text-muted-foreground">TLD Core Modules</span>
              <span className="font-mono font-bold text-foreground">
                {analyticsContent.tld_owned_modules_count}
              </span>
            </div>
            <div className="flex justify-between py-2">
              <span className="text-muted-foreground">Organization-Owned Modules</span>
              <span className="font-mono font-bold text-foreground">
                {analyticsContent.org_owned_modules_count}
              </span>
            </div>
            <div className="flex justify-between py-2">
              <span className="text-muted-foreground">Verified Lab Completions</span>
              <span className="font-mono font-bold text-emerald-500">
                {analyticsContent.verified_lab_completions}
              </span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

