// web/frontend/components/org/tabs/learning-paths-tab.tsx

"use client";

import React from "react";
import { Pencil, Plus } from "lucide-react";
import { Button } from "@/components/ui/button";
import { EmptyState } from "@/components/shared/empty-state";
import type { LearningPathResponse } from "@/lib/types";

interface OrgLearningPathsTabProps {
  learningPaths: LearningPathResponse[];
  canManagePaths?: boolean;
  onCreatePath: () => void;
  onEditPath: (path: LearningPathResponse) => void;
}

export function OrgLearningPathsTab({
  learningPaths,
  canManagePaths = false,
  onCreatePath,
  onEditPath,
}: OrgLearningPathsTabProps) {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between gap-4">
        <div>
          <h3 className="text-sm font-bold text-foreground">Custom Learning Paths</h3>
          <p className="text-xs text-muted-foreground">
            Curate ordered modules tailored for your organization.
          </p>
        </div>
        {canManagePaths && (
          <Button
            size="sm"
            onClick={onCreatePath}
            className="rounded-none bg-[var(--accent-primary)] text-white dark:text-black hover:opacity-90 font-bold text-xs h-9 px-3.5 cursor-pointer gap-1.5"
          >
            <Plus className="h-3.5 w-3.5" />
            <span>New Learning Path</span>
          </Button>
        )}
      </div>

      {learningPaths.length === 0 ? (
        <EmptyState
          description={
            canManagePaths
              ? 'No learning paths created yet. Click "New Learning Path" to build one.'
              : "No custom learning paths created yet."
          }
        />
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 relative overflow-visible">
          {learningPaths.map((lp, idx) => {
            const isLastRow =
              idx >= learningPaths.length - (learningPaths.length % 2 === 0 ? 2 : 1);
            const isRightCol = idx % 2 === 1;
            const statusStyle =
              lp.status === "active"
                ? "bg-emerald-500/10 text-emerald-500 border-emerald-500/20"
                : lp.status === "archived"
                  ? "bg-amber-500/10 text-amber-500 border-amber-500/20"
                  : "bg-muted text-muted-foreground border-border";

            return (
              <div key={lp.id} className="relative">
                <div className="p-6 flex flex-col justify-between gap-4 h-full">
                  <div className="space-y-3">
                    <div className="flex items-center justify-between gap-2">
                      <h4 className="text-base font-bold text-foreground">{lp.name}</h4>
                      <div className="flex items-center gap-1.5">
                        <span
                          className={`text-[10px] uppercase font-mono px-2 py-0.5 rounded-none border font-bold ${statusStyle}`}
                        >
                          {lp.status}
                        </span>
                        <span className="text-[10px] uppercase font-mono px-2 py-0.5 rounded-none bg-muted font-bold">
                          {lp.visibility}
                        </span>
                      </div>
                    </div>
                    <p className="text-xs font-mono text-muted-foreground">{lp.slug}</p>
                    <p className="text-xs text-muted-foreground">
                      {lp.description || "No description provided."}
                    </p>
                    <div className="flex items-center justify-between pt-2 text-xs">
                      <span className="text-muted-foreground font-mono">Curated Modules:</span>
                      <span className="font-bold font-mono text-foreground">
                        {lp.module_count} modules
                      </span>
                    </div>
                  </div>

                  <div className="pt-2">
                    <Button
                      size="sm"
                      variant="outline"
                      onClick={() => onEditPath(lp)}
                      className="w-full text-xs font-semibold rounded-none border-border h-8 cursor-pointer gap-1.5"
                    >
                      <Pencil className="h-3.5 w-3.5" />
                      <span>{canManagePaths ? "Edit Learning Path" : "View Learning Path"}</span>
                    </Button>
                  </div>
                </div>
                {!isRightCol && <div className="matrix-line-v right-0 hidden md:block" />}
                {!isLastRow && <div className="matrix-line-h bottom-0" />}
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
