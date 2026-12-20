"use client";

import React from "react";
import { ArrowDownRight, ArrowUpRight, BarChart3 } from "lucide-react";

interface TooltipPayloadItem {
  name?: string;
  value?: number | string;
  color?: string;
}

interface MatrixTooltipProps {
  active?: boolean;
  payload?: TooltipPayloadItem[];
  label?: string;
  unit?: string;
}

export function MatrixTooltip({ active, payload, label, unit = "" }: MatrixTooltipProps) {
  if (!active || !payload || payload.length === 0) return null;
  return (
    <div className="bg-popover border border-border px-3 py-2 rounded-none shadow-md text-xs font-mono">
      {label && <p className="text-muted-foreground font-semibold mb-1">{label}</p>}
      <div className="space-y-0.5">
        {payload.map((entry, idx) => (
          <div key={idx} className="flex items-center justify-between gap-4">
            <span className="flex items-center gap-1.5 text-foreground">
              <span
                className="inline-block w-2 h-2 rounded-none"
                style={{ backgroundColor: entry.color || "var(--accent-primary)" }}
              />
              {entry.name}
            </span>
            <span className="font-bold text-foreground">
              {entry.value}
              {unit ? ` ${unit}` : ""}
            </span>
          </div>
        ))}
      </div>
    </div>
  );
}

export function DeltaBadge({ delta }: { delta?: number | null }) {
  if (delta === undefined || delta === null) return null;
  const isPositive = delta > 0;
  const isNegative = delta < 0;
  return (
    <span
      className={`inline-flex items-center gap-0.5 text-[10px] font-mono font-bold px-1.5 py-0.5 border ${
        isPositive
          ? "text-emerald-600 dark:text-emerald-400 border-emerald-500/30 bg-emerald-500/10"
          : isNegative
          ? "text-red-600 dark:text-red-400 border-red-500/30 bg-red-500/10"
          : "text-muted-foreground border-border bg-muted/40"
      }`}
    >
      {isPositive && <ArrowUpRight className="h-3 w-3" />}
      {isNegative && <ArrowDownRight className="h-3 w-3" />}
      {isPositive ? `+${delta}%` : `${delta}%`}
    </span>
  );
}

export function EmptyChartState({ message }: { message: string }) {
  return (
    <div className="h-56 flex flex-col items-center justify-center gap-2 text-center border border-dashed border-border/70 bg-muted/10">
      <BarChart3 className="h-6 w-6 text-muted-foreground/50" />
      <p className="text-xs font-mono text-muted-foreground">{message}</p>
    </div>
  );
}

