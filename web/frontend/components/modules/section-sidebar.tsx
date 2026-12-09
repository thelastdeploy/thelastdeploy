// web/frontend/components/modules/section-sidebar.tsx

"use client";

import { useState } from "react";
import { Section } from "@/lib/types";
import {
  BookOpen,
  Check,
  CheckCircle2,
  ChevronDown,
  Copy,
  ExternalLink,
  Terminal,
} from "lucide-react";

interface Props {
  sections: Section[];
  activeId: string | null;
  onSelect: (section: Section) => void;
  isSectionComplete: (section: Section) => boolean;
}

const CLI_INSTALL_CMD = "curl -fsSL https://install.thelastdeploy.com | sh";

function getCliDocsUrl(): string {
  if (process.env.NEXT_PUBLIC_DOCS_URL) {
    return `${process.env.NEXT_PUBLIC_DOCS_URL.replace(/\/$/, "")}/getting-started/installation`;
  }
  if (process.env.NEXT_PUBLIC_LANDING_URL) {
    return `${process.env.NEXT_PUBLIC_LANDING_URL.replace(/\/$/, "")}/docs/getting-started/installation`;
  }
  if (
    typeof window !== "undefined" &&
    (window.location.hostname === "localhost" ||
      window.location.hostname.endsWith(".localhost") ||
      window.location.hostname === "127.0.0.1")
  ) {
    return "http://localhost:9002/docs/getting-started/installation";
  }
  return "https://docs.thelastdeploy.com/getting-started/installation";
}

export function SectionSidebar({ sections, activeId, onSelect, isSectionComplete }: Props) {
  const [helpOpen, setHelpOpen] = useState(false);
  const [copiedCmd, setCopiedCmd] = useState(false);

  const handleCopyInstall = () => {
    navigator.clipboard.writeText(CLI_INSTALL_CMD);
    setCopiedCmd(true);
    setTimeout(() => setCopiedCmd(false), 1800);
  };

  return (
    <aside className="relative w-64 shrink-0 bg-card/60 overflow-y-auto hidden md:flex md:flex-col">
      {/* Fading vertical divider separating sidebar and content */}
      <div
        className="pointer-events-none absolute top-0 bottom-0 right-0 w-px z-20"
        style={{
          background: "linear-gradient(180deg, transparent 0%, var(--border) 12%, var(--border) 88%, transparent 100%)",
        }}
      />

      <div className="p-4 flex-1 flex flex-col">
        <p className="text-[10px] font-black uppercase tracking-widest text-muted-foreground/55 mb-4 pl-2">
          Course Syllabus
        </p>

        <div className="flex flex-col">
          {sections.map((section, index) => {
            const isActive = activeId === section.id;
            const completed = isSectionComplete(section);
            const totalXp = section.xp + section.labs.reduce((sum, l) => sum + l.xp, 0);

            return (
              <div key={section.id} className="relative group/step flex flex-col">
                {/* Vertical Stepper Connector Line */}
                {index < sections.length - 1 && (
                  <div className="absolute left-[21px] top-8 bottom-0 w-px bg-border group-hover/step:bg-muted-foreground/25 transition-colors z-0" />
                )}

                <button
                  onClick={() => onSelect(section)}
                  className={`relative w-full text-left pl-3 pr-2 py-3.5 rounded-none transition-colors flex items-start gap-4 cursor-pointer ${
                    isActive
                      ? "bg-[rgba(var(--accent-primary-rgb),0.06)]"
                      : "hover:bg-muted/30"
                  }`}
                >
                  {/* Active left accent bar */}
                  {isActive && (
                    <span
                      className="absolute left-0 top-2 bottom-2 w-0.5"
                      style={{ backgroundColor: "var(--accent-primary)" }}
                    />
                  )}

                  {/* Stepper bubble */}
                  <div className="relative shrink-0 mt-0.5 flex items-center justify-center w-5 h-5 rounded-full z-10">
                    {completed ? (
                      <CheckCircle2 className="h-5 w-5 text-[var(--accent-primary)] bg-background rounded-full shrink-0" />
                    ) : (
                      <div
                        className={`w-5 h-5 rounded-full border-2 flex items-center justify-center bg-background text-[9px] font-mono font-bold shrink-0 transition-colors ${
                          isActive
                            ? "border-[var(--accent-primary)] text-[var(--accent-primary)]"
                            : "border-border text-muted-foreground/60"
                        }`}
                      >
                        {index + 1}
                      </div>
                    )}
                  </div>

                  {/* Syllabus Details */}
                  <div className="min-w-0 flex-1">
                    <p
                      className={`text-xs font-bold leading-snug truncate transition-colors ${
                        isActive
                          ? "text-foreground font-black"
                          : completed
                            ? "text-muted-foreground"
                            : "text-muted-foreground/80 group-hover/step:text-foreground"
                      }`}
                    >
                      {section.title}
                    </p>
                    <div className="flex items-center gap-2 mt-1.5">
                      <span className="text-[10px] text-muted-foreground/50 flex items-center gap-0.5 font-medium">
                        <BookOpen className="h-2.5 w-2.5" />
                        {section.labs.length > 0
                          ? `${section.labs.length} lab${section.labs.length !== 1 ? "s" : ""}`
                          : "Reading"}
                      </span>
                      <span className="text-[10px] font-mono font-black text-[var(--accent-primary)]/80">
                        +{totalXp} XP
                      </span>
                    </div>
                  </div>
                </button>

                {/* Horizontal fading divider between sections */}
                {index < sections.length - 1 && (
                  <div
                    className="h-px w-full pointer-events-none"
                    style={{
                      background: "linear-gradient(90deg, transparent 0%, var(--border) 18%, var(--border) 82%, transparent 100%)",
                    }}
                  />
                )}
              </div>
            );
          })}
        </div>

        {/* Expandable CLI Quick-Start Help */}
        <div className="mt-6 pt-4">
          <div
            className="h-px w-full pointer-events-none mb-4"
            style={{
              background: "linear-gradient(90deg, transparent 0%, var(--border) 18%, var(--border) 82%, transparent 100%)",
            }}
          />

          <button
            type="button"
            onClick={() => setHelpOpen((prev) => !prev)}
            className="w-full flex items-center justify-between gap-2 px-2 py-2 text-left text-xs font-semibold text-muted-foreground hover:text-foreground transition-colors cursor-pointer"
          >
            <span className="flex items-start gap-2 min-w-0">
              <Terminal className="h-3.5 w-3.5 shrink-0 mt-0.5 text-[var(--accent-primary)]" />
              <span className="leading-snug">Not sure how to run labs?</span>
            </span>
            <ChevronDown
              className={`h-3.5 w-3.5 shrink-0 transition-transform duration-200 ${
                helpOpen ? "rotate-180" : ""
              }`}
            />
          </button>

          {helpOpen && (
            <div className="mt-2 px-2 pb-2 space-y-3 text-xs">
              <p className="text-[11px] text-muted-foreground leading-relaxed">
                Labs run locally in your terminal via the <code className="font-mono text-[var(--accent-primary)]">tld</code> CLI:
              </p>

              <div className="space-y-1.5">
                <p className="text-[10px] font-mono uppercase tracking-wider text-muted-foreground/70">
                  1. Install CLI
                </p>
                <div className="relative border border-border bg-background px-2.5 py-2 font-mono text-[10px] text-foreground break-all pr-7">
                  {CLI_INSTALL_CMD}
                  <button
                    type="button"
                    onClick={handleCopyInstall}
                    title="Copy install command"
                    className="absolute top-1.5 right-1.5 p-1 text-muted-foreground hover:text-foreground cursor-pointer"
                  >
                    {copiedCmd ? (
                      <Check className="h-3 w-3 text-[var(--accent-primary)]" />
                    ) : (
                      <Copy className="h-3 w-3" />
                    )}
                  </button>
                </div>
              </div>

              <div className="space-y-1">
                <p className="text-[10px] font-mono uppercase tracking-wider text-muted-foreground/70">
                  2. Authenticate & run
                </p>
                <div className="border border-border bg-background px-2.5 py-2 font-mono text-[10px] text-muted-foreground space-y-1">
                  <p><span className="text-[var(--accent-primary)]">❯</span> <span className="text-foreground">tld login</span></p>
                  <p><span className="text-[var(--accent-primary)]">❯</span> <span className="text-foreground">tld start &lt;lab-id&gt;</span></p>
                  <p><span className="text-[var(--accent-primary)]">❯</span> <span className="text-foreground">tld check</span></p>
                </div>
              </div>

              <div className="pt-1">
                <a
                  href={getCliDocsUrl()}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex items-center gap-1.5 text-[11px] font-semibold text-[var(--accent-primary)] hover:underline"
                >
                  <span>Still confused? See full CLI guide</span>
                  <ExternalLink className="h-3 w-3 shrink-0" />
                </a>
              </div>
            </div>
          )}
        </div>
      </div>
    </aside>
  );
}
