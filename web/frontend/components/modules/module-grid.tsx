// web/frontend/components/modules/module-grid.tsx

"use client";

import { useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { useModulePages } from "@/hooks/use-modules";
import { ModuleCard } from "./module-card";
import { DIFFICULTIES, ModuleFilters, TOPICS } from "./module-filters";

export function ModuleGrid() {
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

  const { modules, total, columns, loading, error, loadMore } =
    useModulePages(topic, difficulty, searchQuery);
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
          resultCount={modules.length}
          totalCount={total}
        />
      </div>

      {error && (
        <div role="alert" className="py-6 text-center">
          Could not load modules.{" "}
          <button type="button" className="underline" onClick={loadMore}>Retry</button>
        </div>
      )}
      {loading && !modules.length ? <ModuleSkeletons /> : null}
      {!loading && !error && modules.length === 0 && (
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
      )}
      {modules.length > 0 && (
        <>
          <div className="relative overflow-visible">
            {/* Continuous Vertical Divider Lines across all rows */}
            <div className="matrix-line-v left-1/3 hidden lg:block" />
            <div className="matrix-line-v left-2/3 hidden lg:block" />

            {/* Row Chunks with Continuous Horizontal Dividers */}
            <div className="flex flex-col relative">
              {Array.from({ length: Math.ceil(modules.length / columns) }, (_, rIdx) => {
                const row = modules.slice(rIdx * columns, (rIdx + 1) * columns);
                const isLastRow = rIdx === Math.ceil(modules.length / columns) - 1;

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
          <div className="mt-8 text-center">
            <p className="text-sm text-muted-foreground" aria-live="polite">
              Showing {modules.length} of {total} modules
            </p>
            {!error && modules.length < total && (
              <button
                type="button"
                className="mt-3 cursor-pointer border border-border px-5 py-2 text-sm font-semibold hover:border-[var(--accent-primary)]"
                disabled={loading}
                onClick={loadMore}
              >
                {loading ? "Loading..." : "Load more modules"}
              </button>
            )}
          </div>
        </>
      )}
    </div>
  );
}

const INITIAL_ROWS = 4;

export function ModuleSkeletons() {
  return (
    <div role="status" aria-label="Loading modules" className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3">
      {Array.from({ length: INITIAL_ROWS * 3 }, (_, i) => (
        <div
          key={i}
          aria-hidden="true"
          className={i < 4 ? "p-3" : i < 8 ? "hidden p-3 md:block" : "hidden p-3 lg:block"}
        >
          <div className="tld-shimmer min-h-[260px] motion-reduce:animate-none" />
        </div>
      ))}
    </div>
  );
}
