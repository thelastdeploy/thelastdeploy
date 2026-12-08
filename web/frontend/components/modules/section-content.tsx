// web/frontend/components/modules/section-content.tsx

"use client";

import { useRef, useEffect, useCallback } from "react";
import { Section, ModuleDetail } from "@/lib/types";
import { LabBlock } from "./lab-block";
import { CheckCircle2, ArrowLeft, ChevronRight, RefreshCw } from "lucide-react";
import Link from "next/link";
import { MarkdownRenderer } from "@/components/shared/markdown-renderer";

interface Props {
  section: Section;
  module: ModuleDetail;
  isLoggedIn: boolean;
  isSectionComplete: (section: Section) => boolean;
  onScrollComplete: (sectionId: string, sectionXp: number) => void;
  onNavigate: (section: Section) => void;
  onRefresh: () => void;
  refreshing: boolean;
}

export function SectionContent({
  section,
  module,
  isLoggedIn,
  isSectionComplete,
  onScrollComplete,
  onNavigate,
  onRefresh,
  refreshing,
}: Props) {
  const sentinelRef = useRef<HTMLDivElement>(null);
  const firedRef = useRef(false);
  const scrolledToBottomRef = useRef(false);

  // Reset both flags when switching sections
  useEffect(() => {
    firedRef.current = false;
    scrolledToBottomRef.current = false;
  }, [section.id]);

  // Attempt completion — called whenever scroll or labs state changes
  const tryComplete = useCallback(() => {
    if (!isLoggedIn) return;
    if (isSectionComplete(section)) return;
    if (firedRef.current) return;
    if (!scrolledToBottomRef.current) return;

    if (section.labs.length === 0) {
      firedRef.current = true;
      onScrollComplete(section.id, section.xp);
    } else {
      const allLabsDone = section.labs.every((l) => l.completed);
      if (allLabsDone) {
        firedRef.current = true;
        onScrollComplete(section.id, section.xp);
      }
    }
  }, [section, isLoggedIn, isSectionComplete, onScrollComplete]);

  // Intersection observer — records that user scrolled to bottom
  useEffect(() => {
    if (!isLoggedIn || !sentinelRef.current) return;
    if (isSectionComplete(section)) return;

    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting && !scrolledToBottomRef.current) {
          scrolledToBottomRef.current = true;
          tryComplete();
        }
      },
      { threshold: 0.1 }
    );

    observer.observe(sentinelRef.current);
    return () => observer.disconnect();
  }, [section.id, isLoggedIn, isSectionComplete, tryComplete]);

  // Re-attempt when labs update
  useEffect(() => {
    tryComplete();
  }, [section.labs, tryComplete]);

  const completed = isSectionComplete(section);
  const prevSection = module.sections.find((s) => s.order === section.order - 1);
  const nextSection = module.sections.find((s) => s.order === section.order + 1);

  return (
    <div className="max-w-3xl mx-auto px-6 py-8">

      {/* Section header */}
      <div className="flex items-start justify-between gap-4 mb-8">
        <div>
          <h2 className="text-2xl font-black text-foreground">{section.title}</h2>
          <p className="text-xs text-muted-foreground mt-1.5">
            {section.labs.length > 0
              ? `${section.labs.length} lab${section.labs.length !== 1 ? "s" : ""} · ${section.xp + section.labs.reduce((s, l) => s + l.xp, 0)} XP total`
              : `Reading · +${section.xp} XP`}
          </p>
        </div>
        {completed && (
          <div className="flex items-center gap-1.5 px-2.5 py-1 rounded-none text-[11px] font-mono font-bold uppercase tracking-wider shrink-0 bg-[rgba(var(--accent-primary-rgb),0.08)] border border-[rgba(var(--accent-primary-rgb),0.3)] text-[var(--accent-primary)]">
            <CheckCircle2 className="h-3.5 w-3.5" />
            Completed
          </div>
        )}
      </div>

      {/* Markdown renderer */}
      {section.content ? (
        <div className="mb-10">
          <MarkdownRenderer content={section.content} />
        </div>
      ) : (
        <div className="space-y-3 mb-10">
          <div className="h-3.5 tld-shimmer rounded-none w-3/4" />
          <div className="h-3.5 tld-shimmer rounded-none w-full" />
          <div className="h-3.5 tld-shimmer rounded-none w-5/6" />
          <div className="border border-border bg-card p-4 my-4 space-y-2">
            <div className="h-3 tld-shimmer rounded-none w-1/3" />
            <div className="h-3 tld-shimmer rounded-none w-3/4" />
          </div>
          <div className="h-3.5 tld-shimmer rounded-none w-2/3" />
        </div>
      )}

      {/* Labs */}
      {section.labs.length > 0 && (
        <div className="space-y-4 mb-8">
          <div className="flex items-center justify-between">
            <h3 className="font-bold text-sm uppercase tracking-widest text-muted-foreground/60">Labs</h3>
            {isLoggedIn && (
              <button
                onClick={onRefresh}
                disabled={refreshing}
                className="flex items-center gap-1.5 text-xs font-semibold px-3 py-1.5 rounded-none border border-border text-muted-foreground hover:text-foreground hover:bg-muted hover:border-muted-foreground/40 transition-all disabled:opacity-50 cursor-pointer"
              >
                <RefreshCw className={`h-3 w-3 ${refreshing ? "animate-spin" : ""}`} />
                {refreshing ? "Checking..." : "Refresh Progress"}
              </button>
            )}
          </div>
          {section.labs.map((lab) => (
            <LabBlock key={lab.id} lab={lab} moduleId={module.id} isLoggedIn={isLoggedIn} />
          ))}
        </div>
      )}

      {/* Scroll sentinel */}
      <div ref={sentinelRef} className="h-1" />

      {/* Prev / Next navigation */}
      <div className="flex items-center justify-between mt-10 pt-6 border-t border-border">
        {prevSection ? (
          <button
            onClick={() => onNavigate(prevSection)}
            className="flex items-center gap-2 text-sm text-muted-foreground hover:text-foreground transition-colors cursor-pointer"
          >
            <ArrowLeft className="h-4 w-4" />
            Previous
          </button>
        ) : <div />}

        {nextSection ? (
          <button
            onClick={() => onNavigate(nextSection)}
            className="flex items-center gap-2 text-sm font-semibold hover:opacity-85 transition-opacity cursor-pointer text-[var(--accent-primary)]"
          >
            Next Section <ChevronRight className="h-4 w-4" />
          </button>
        ) : (
          <Link
            href="/modules"
            className="flex items-center gap-2 text-sm font-semibold hover:opacity-85 transition-opacity cursor-pointer text-[var(--accent-primary)]"
          >
            Back to Modules <ChevronRight className="h-4 w-4" />
          </Link>
        )}
      </div>
    </div>
  );
}