// web/frontend/components/modules/lab-block.tsx

"use client";

import { useState } from "react";
import Link from "next/link";
import { Lab } from "@/lib/types";
import { Check, CheckCircle2, Circle, Copy, Terminal } from "lucide-react";

interface Props {
  lab: Lab;
  moduleId: string;
  isLoggedIn: boolean;
}

export function LabBlock({ lab, isLoggedIn }: Props) {
  const [copied, setCopied] = useState(false);

  const handleCopy = () => {
    navigator.clipboard.writeText(`tld start ${lab.id}`);
    setCopied(true);
    setTimeout(() => setCopied(false), 1800);
  };

  return (
    <div className="rounded-none border border-border bg-card/50 transition-colors duration-300">
      {/* Header */}
      <div className="px-5 py-3.5 border-b border-border bg-muted/25 flex items-center justify-between gap-4">
        <div className="flex items-center gap-3 min-w-0">
          {lab.completed ? (
            <CheckCircle2 className="h-4 w-4 shrink-0 text-[var(--accent-primary)]" />
          ) : (
            <Circle className="h-4 w-4 text-muted-foreground/40 shrink-0" />
          )}
          <div className="min-w-0">
            <p className="font-bold text-sm text-foreground truncate">{lab.title}</p>
            <p className="text-[10px] font-mono text-muted-foreground/60 mt-0.5 truncate">{lab.id}</p>
          </div>
        </div>
        <span className="font-mono text-xs font-bold shrink-0 text-[var(--accent-primary)]">
          +{lab.xp} XP
        </span>
      </div>

      {/* Body */}
      <div className="px-5 py-4">
        {!isLoggedIn ? (
          <div className="flex items-center justify-between gap-4">
            <p className="text-sm text-muted-foreground">Sign in to track your progress on this lab.</p>
            <Link
              href="/login"
              className="px-4 py-2 rounded-none text-xs font-bold uppercase tracking-wider shrink-0 bg-[var(--accent-primary)] hover:opacity-90 transition-opacity text-white dark:text-black"
            >
              Sign in
            </Link>
          </div>
        ) : lab.completed ? (
          <div className="flex items-center gap-3.5">
            <div
              className="w-9 h-9 rounded-none border flex items-center justify-center shrink-0"
              style={{
                backgroundColor: "rgba(var(--accent-primary-rgb),0.08)",
                borderColor: "rgba(var(--accent-primary-rgb),0.3)",
              }}
            >
              <CheckCircle2 className="h-4 w-4 text-[var(--accent-primary)]" />
            </div>
            <div>
              <p className="font-bold text-foreground text-sm">Lab completed</p>
              <p className="text-xs text-muted-foreground mt-0.5">
                You earned{" "}
                <span className="font-mono font-bold text-[var(--accent-primary)]">
                  +{lab.xp} XP
                </span>{" "}
                for this lab.
              </p>
            </div>
          </div>
        ) : (
          <div className="space-y-3.5">
            <div className="flex items-start gap-3">
              <div className="w-9 h-9 rounded-none bg-muted/50 border border-border flex items-center justify-center shrink-0">
                <Terminal className="h-4 w-4 text-muted-foreground/70" />
              </div>
              <div>
                <p className="font-bold text-sm text-foreground">Complete this lab in your terminal</p>
                <p className="text-xs text-muted-foreground mt-0.5">
                  Use the{" "}
                  <code className="text-[11px] bg-muted px-1.5 py-0.5 rounded-none border border-border font-mono text-[var(--accent-primary)]">
                    tld
                  </code>{" "}
                  CLI agent to start and validate this lab.
                </p>
              </div>
            </div>

            <div className="relative rounded-none border border-border bg-background px-4 py-3 font-mono text-xs space-y-1.5">
              <button
                type="button"
                onClick={handleCopy}
                title="Copy start command"
                className="absolute top-2.5 right-2.5 p-1.5 rounded-none border border-transparent hover:border-border text-muted-foreground hover:text-foreground transition-colors cursor-pointer"
              >
                {copied ? (
                  <Check className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
                ) : (
                  <Copy className="h-3.5 w-3.5" />
                )}
              </button>
              <p className="pr-8">
                <span className="text-[var(--accent-primary)]">❯</span>{" "}
                <span className="text-foreground">tld start {lab.id}</span>
              </p>
              <p className="text-muted-foreground/60 text-[11px]"># Complete the task shown in your terminal</p>
              <p>
                <span className="text-[var(--accent-primary)]">❯</span>{" "}
                <span className="text-foreground">tld check</span>
              </p>
            </div>

            {lab.estimated_minutes && (
              <p className="text-[11px] font-mono text-muted-foreground/60">
                Estimated time: ~{lab.estimated_minutes} minutes
              </p>
            )}
          </div>
        )}
      </div>
    </div>
  );
}
