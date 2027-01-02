// web/frontend/components/modules/module-grid.tsx

"use client";

import { useEffect, useMemo, useState } from "react";
import { useSearchParams } from "next/navigation";
import { Module } from "@/lib/types";
import { ModuleCard } from "./module-card";
import { DIFFICULTIES, ModuleFilters, TOPICS } from "./module-filters";

export function ModuleGrid({ modules }: { modules: Module[] }) {
  const searchParams = useSearchParams();
  // Next updates useSearchParams in a transition; typing needs immediate local
  // state so a rapid sequence of keystrokes isn't replaced by a stale query.
  const [searchQuery, setSearchQuery] = useState(searchParams.get("q") ?? "");
  useEffect(() => {
    setSearchQuery(new URLSearchParams(window.location.search).get("q") ?? "");
  }, [searchParams]);
  const topic = TOPICS.find(({ key }) => key === searchParams.get("topic"))?.key ?? "all";
  const difficulty = DIFFICULTIES.find(({ key }) => key === searchParams.get("difficulty"))?.key ?? "all";

  const updateFilters = (updates: Partial<Record<"q" | "topic" | "difficulty", string>>) => {
    if (updates.q !== undefined) setSearchQuery(updates.q);
    // Read the live URL so consecutive changes don't overwrite each other.
    const url = new URL(window.location.href);
    for (const [key, value] of Object.entries(updates)) {
      if (!value || (key !== "q" && value === "all")) url.searchParams.delete(key);
      else url.searchParams.set(key, value);
    }
    // Next integrates native history updates with useSearchParams without navigation.
    window.history.replaceState(null, "", url.pathname + url.search + url.hash);
  };

  const filtered = useMemo(() => {
    return modules.filter((m) => {
      if (topic !== "all" && m.topic !== topic) return false;
      if (difficulty !== "all" && m.difficulty !== difficulty) return false;
      if (searchQuery) {
        const q = searchQuery.toLowerCase();
        const titleMatch = m.title.toLowerCase().includes(q);
        const descMatch = m.description?.toLowerCase().includes(q) ?? false;
        if (!titleMatch && !descMatch) return false;
      }
      return true;
    });
  }, [modules, topic, difficulty, searchQuery]);

  const hasActiveFilters = searchQuery || topic !== "all" || difficulty !== "all";

  return (
    <div>
      <div className="mb-10">
        <ModuleFilters
          searchQuery={searchQuery}
          onSearchChange={(q) => updateFilters({ q })}
          selectedTopic={topic}
          onTopicChange={(topic) => updateFilters({ topic })}
          selectedDifficulty={difficulty}
          onDifficultyChange={(difficulty) => updateFilters({ difficulty })}
          resultCount={filtered.length}
          totalCount={modules.length}
        />
      </div>

      {filtered.length === 0 ? (
        <div className="flex flex-col items-center justify-center py-20 text-center">
          <p className="text-muted-foreground text-sm font-semibold mb-1">
            {searchQuery
              ? `No modules matching "${searchQuery}"`
              : "No modules match your filters"}
          </p>
          <p className="text-xs text-muted-foreground/60 mb-4">
            Try adjusting your search or filter criteria
          </p>
          {hasActiveFilters && (
            <button
              onClick={() => updateFilters({ q: "", topic: "all", difficulty: "all" })}
              className="text-sm font-semibold text-[var(--accent-primary)] hover:underline cursor-pointer"
            >
              Clear all filters
            </button>
          )}
        </div>
      ) : (
        <div className="relative overflow-visible">
          {/* Continuous Vertical Divider Lines across all rows */}
          <div className="matrix-line-v left-1/3 hidden lg:block" />
          <div className="matrix-line-v left-2/3 hidden lg:block" />

          {/* Row Chunks with Continuous Horizontal Dividers */}
          <div className="flex flex-col relative">
            {Array.from({ length: Math.ceil(filtered.length / 3) }, (_, rIdx) => {
              const row = filtered.slice(rIdx * 3, rIdx * 3 + 3);
              const isLastRow = rIdx === Math.ceil(filtered.length / 3) - 1;

              return (
                <div key={rIdx} className="relative">
                  <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3">
                    {row.map((m, cIdx) => {
                      const isLastInColMobile = isLastRow && cIdx === row.length - 1;

                      return (
                        <div
                          key={m.id}
                          className={`group relative p-2.5 sm:p-3 text-left transition-colors border-0 ${
                            !isLastInColMobile ? "max-lg:border-b max-lg:border-border/40" : ""
                          }`}
                        >
                          <ModuleCard module={m} />
                        </div>
                      );
                    })}
                  </div>

                  {/* Continuous Horizontal Row Divider Line (omitted on last row) */}
                  {!isLastRow && (
                    <div className="matrix-line-h bottom-0 hidden lg:block" />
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