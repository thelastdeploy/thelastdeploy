"use client";

import { useState } from "react";
import { Input } from "@/components/ui/input";
import { EmptyState } from "@/components/shared/empty-state";
import { Check, Search, Terminal } from "lucide-react";
import type { User } from "@/lib/types";
import type { Rank } from "@/lib/ranks";

function getTopicBadge(labId: string) {
  if (labId.startsWith("dkr-")) {
    return { label: "Docker", color: "text-blue-400 bg-blue-500/10 border-blue-500/20" };
  }
  if (labId.startsWith("k8s-")) {
    return { label: "Kubernetes", color: "text-indigo-400 bg-indigo-500/10 border-indigo-500/20" };
  }
  if (labId.startsWith("lnx-")) {
    return { label: "Linux", color: "text-orange-400 bg-orange-500/10 border-orange-500/20" };
  }
  if (labId.startsWith("git-")) {
    return { label: "Git", color: "text-red-400 bg-red-500/10 border-red-500/20" };
  }
  return { label: "System", color: "text-muted-foreground bg-muted border-border" };
}

interface ProfileOverviewTabProps {
  user: User;
  rank: Rank;
}

export function ProfileOverviewTab({ user, rank }: ProfileOverviewTabProps) {
  const [labSearch, setLabSearch] = useState("");

  const filteredLabs = user.completed_labs.filter((labId) =>
    labId.toLowerCase().includes(labSearch.toLowerCase())
  );

  const dockerCompleted = user.completed_labs.filter((id) => id.startsWith("dkr-")).length;
  const k8sCompleted = user.completed_labs.filter((id) => id.startsWith("k8s-")).length;
  const lnxCompleted = user.completed_labs.filter((id) => id.startsWith("lnx-")).length;
  const gitCompleted = user.completed_labs.filter((id) => id.startsWith("git-")).length;

  return (
    <div className="relative overflow-visible grid grid-cols-1 md:grid-cols-3">
      <div className="matrix-line-v left-1/3 hidden md:block" />

      {/* Left Column: Activity Summary & Topic Mastery */}
      <div className="md:col-span-1 flex flex-col">
        <div className="relative p-6 space-y-4">
          <div>
            <h2 className="text-base font-semibold tracking-tight text-foreground">
              Activity Summary
            </h2>
            <p className="text-xs text-muted-foreground mt-0.5">{rank.description}</p>
          </div>
          <div className="divide-y divide-border/50 border-t border-border/50">
            <div className="flex justify-between items-center py-2.5">
              <span className="text-xs font-mono text-muted-foreground">Labs Completed</span>
              <span className="font-bold text-foreground font-mono text-sm">
                {user.completed_labs.length}
              </span>
            </div>
            <div className="flex justify-between items-center py-2.5">
              <span className="text-xs font-mono text-muted-foreground">Reading Sections</span>
              <span className="font-bold text-foreground font-mono text-sm">
                {user.completed_sections.length}
              </span>
            </div>
            <div className="flex justify-between items-center py-2.5">
              <span className="text-xs font-mono text-muted-foreground">Rank Tier</span>
              <span className="font-bold font-mono text-[11px] uppercase tracking-wide px-2 py-0.5 rounded-none bg-[var(--accent-primary)]/10 text-[var(--accent-primary)] border border-[var(--accent-primary)]/20">
                {rank.label}
              </span>
            </div>
          </div>
          <div className="matrix-line-h bottom-0" />
        </div>

        <div className="p-6 space-y-4">
          <div>
            <h2 className="text-base font-semibold tracking-tight text-foreground">
              Topic Mastery
            </h2>
            <p className="text-xs text-muted-foreground mt-0.5">Your progress across disciplines</p>
          </div>
          <div className="space-y-4">
            {[
              { label: "Docker", count: dockerCompleted, dot: "bg-blue-400", text: "text-blue-400" },
              { label: "Kubernetes", count: k8sCompleted, dot: "bg-indigo-400", text: "text-indigo-400" },
              { label: "Linux", count: lnxCompleted, dot: "bg-orange-400", text: "text-orange-400" },
              { label: "Git", count: gitCompleted, dot: "bg-red-400", text: "text-red-400" },
            ].map((topic) => (
              <div key={topic.label} className="space-y-1.5">
                <div className="flex justify-between items-center text-xs">
                  <span className={`font-bold flex items-center gap-1.5 ${topic.text}`}>
                    <span className={`w-2 h-2 rounded-none ${topic.dot}`} /> {topic.label}
                  </span>
                  <span className="font-mono text-[11px] text-muted-foreground">
                    {topic.count} completed
                  </span>
                </div>
                <div className="w-full bg-muted rounded-none h-1.5 overflow-hidden">
                  <div
                    className={`${topic.dot} h-full rounded-none transition-all duration-500`}
                    style={{ width: `${Math.min(100, topic.count * 10)}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Right 2 Columns: Completed Labs */}
      <div className="md:col-span-2 p-6 space-y-5 max-md:border-t max-md:border-border/50">
        <div className="flex flex-col sm:flex-row justify-between sm:items-center gap-3">
          <h2 className="text-base font-semibold tracking-tight text-foreground">
            Completed Labs & Progress
          </h2>

          {user.completed_labs.length > 0 && (
            <div className="relative w-full sm:w-56">
              <Search className="absolute left-2.5 top-1/2 -translate-y-1/2 h-3.5 w-3.5 text-muted-foreground" />
              <Input
                type="text"
                placeholder="Search labs..."
                value={labSearch}
                onChange={(e) => setLabSearch(e.target.value)}
                className="pl-8 h-9 text-xs font-mono rounded-none"
              />
            </div>
          )}
        </div>

        {user.completed_labs.length === 0 ? (
          <EmptyState
            icon={<Terminal className="h-8 w-8 text-muted-foreground/40" />}
            title="No labs completed yet"
            description="Go to your dashboard to sync and start practicing DevOps labs."
            className="border-0 py-10"
          />
        ) : filteredLabs.length === 0 ? (
          <EmptyState
            description={`No completed labs match "${labSearch}".`}
            className="border-0 py-10"
          />
        ) : (
          <div className="divide-y divide-border/50 border-t border-border/50 max-h-[460px] overflow-y-auto">
            {filteredLabs.map((labId) => {
              const topic = getTopicBadge(labId);
              return (
                <div
                  key={labId}
                  className="matrix-hover-cell flex items-center justify-between px-3 py-3.5 gap-4 group"
                >
                  <div className="flex items-center gap-3.5 min-w-0">
                    <div className="w-7 h-7 rounded-none bg-emerald-500/10 flex items-center justify-center text-emerald-500 border border-emerald-500/20 shrink-0">
                      <Check className="w-3.5 h-3.5 stroke-[2.5]" />
                    </div>
                    <div className="space-y-1 min-w-0">
                      <p className="font-mono font-bold text-foreground text-xs tracking-wide truncate group-hover:text-[var(--accent-primary)] transition-colors">
                        {labId}
                      </p>
                      <span
                        className={`inline-block px-1.5 py-0.5 rounded-none text-[9px] font-mono font-bold tracking-wider uppercase border ${topic.color}`}
                      >
                        {topic.label}
                      </span>
                    </div>
                  </div>

                  <span className="px-2.5 py-0.5 rounded-none text-[10px] font-mono font-bold uppercase bg-emerald-500/10 text-emerald-500 border border-emerald-500/20 select-none shrink-0">
                    Completed
                  </span>
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}
