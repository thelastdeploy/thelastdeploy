// web/frontend/components/org/cohorts/cohort-learning-paths-card.tsx

"use client";

import { BookOpen } from "lucide-react";
import { MatrixCheckbox } from "@/components/ui/matrix-checkbox";
import type { LearningPathResponse } from "@/lib/types";

interface CohortLearningPathsCardProps {
  allPaths: LearningPathResponse[];
  selectedPathIds: number[];
  canManage: boolean;
  onTogglePath: (pathId: number) => void;
}

/** Multi-select card grid for assigning organization learning paths (1:N) to a cohort. */
export function CohortLearningPathsCard({
  allPaths,
  selectedPathIds,
  canManage,
  onTogglePath,
}: CohortLearningPathsCardProps) {
  return (
    <div className="relative pb-6 space-y-4">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground flex items-center gap-2">
            <BookOpen className="h-3.5 w-3.5 text-[var(--accent-primary)]" /> Assigned Learning Paths
          </h2>
          <p className="text-xs text-muted-foreground mt-0.5">
            Select one or more learning paths from this organization for this cohort.
          </p>
        </div>
        <span className="text-xs font-mono text-muted-foreground">
          {selectedPathIds.length} selected
        </span>
      </div>

      {allPaths.length === 0 ? (
        <div className="py-6 text-xs text-muted-foreground font-mono">
          No learning paths exist in this organization yet.
        </div>
      ) : (
        <div className="relative overflow-visible">
          <div className="matrix-line-v left-1/2 hidden md:block" />
          <div className="grid grid-cols-1 md:grid-cols-2">
            {allPaths.map((lp, idx) => {
              const checked = selectedPathIds.includes(lp.id);
              const isLastItem = idx === allPaths.length - 1;
              const isLastRowMd = idx >= allPaths.length - (allPaths.length % 2 === 0 ? 2 : 1);

              return (
                <div key={lp.id} className="relative p-2">
                  <div
                    onClick={() => onTogglePath(lp.id)}
                    className={`matrix-hover-cell flex items-start gap-3 p-4 transition-colors ${
                      canManage ? "cursor-pointer" : "opacity-80"
                    } ${checked ? "bg-[var(--accent-primary)]/5" : ""}`}
                  >
                    <MatrixCheckbox
                      size="sm"
                      checked={checked}
                      disabled={!canManage}
                      onCheckedChange={() => onTogglePath(lp.id)}
                      className="mt-0.5"
                    />
                    <div className="min-w-0 flex-1">
                      <div className="flex items-center justify-between gap-2">
                        <span className="text-xs font-bold text-foreground truncate">{lp.name}</span>
                        <span className="text-[10px] font-mono uppercase px-1.5 py-0.5 bg-muted text-muted-foreground">
                          {lp.status}
                        </span>
                      </div>
                      <p className="text-[11px] font-mono text-muted-foreground mt-0.5">
                        {lp.module_count} modules • {lp.visibility}
                      </p>
                    </div>
                  </div>
                  {!isLastItem && (
                    <div className={`matrix-line-h bottom-0 ${isLastRowMd ? "md:hidden" : ""}`} />
                  )}
                </div>
              );
            })}
          </div>
        </div>
      )}
    </div>
  );
}

