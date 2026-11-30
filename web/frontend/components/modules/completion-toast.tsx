// web/frontend/components/modules/completion-toast.tsx

"use client";

import { useEffect, useState } from "react";
import { CheckCircle2, Zap, X } from "lucide-react";

interface Props {
  sectionTitle: string;
  xpAwarded: number;
  onDismiss: () => void;
}

export function CompletionToast({ sectionTitle, xpAwarded, onDismiss }: Props) {
  const [visible, setVisible] = useState(false);
  const [leaving, setLeaving] = useState(false);

  useEffect(() => {
    const t1 = setTimeout(() => setVisible(true), 10);
    const t2 = setTimeout(() => dismiss(), 3500);
    return () => {
      clearTimeout(t1);
      clearTimeout(t2);
    };
  }, []);

  const dismiss = () => {
    setLeaving(true);
    setTimeout(onDismiss, 300);
  };

  return (
    <div
      className="fixed bottom-6 right-6 z-50 transition-all duration-300"
      style={{
        transform: visible && !leaving ? "translateY(0)" : "translateY(calc(100% + 24px))",
        opacity: visible && !leaving ? 1 : 0,
      }}
    >
      <div
        className="relative flex items-center gap-3.5 px-4 py-3.5 rounded-none border bg-card shadow-lg"
        style={{
          borderColor: "rgba(var(--accent-primary-rgb), 0.45)",
          boxShadow: "0 12px 32px rgba(0, 0, 0, 0.18), 0 0 24px rgba(var(--accent-primary-rgb), 0.1)",
          minWidth: "290px",
          maxWidth: "360px",
        }}
      >
        {/* Sharp Icon Cell */}
        <div
          className="w-9 h-9 rounded-none border flex items-center justify-center shrink-0"
          style={{
            backgroundColor: "rgba(var(--accent-primary-rgb), 0.1)",
            borderColor: "rgba(var(--accent-primary-rgb), 0.3)",
          }}
        >
          <CheckCircle2 className="h-4.5 w-4.5" style={{ color: "var(--accent-primary)" }} />
        </div>

        {/* Text */}
        <div className="flex-1 min-w-0">
          <p className="text-foreground font-black text-xs uppercase tracking-wider">
            Section complete
          </p>
          <p className="text-muted-foreground text-xs truncate mt-0.5">{sectionTitle}</p>
          {xpAwarded > 0 && (
            <div className="flex items-center gap-1 mt-1">
              <Zap className="h-3 w-3" style={{ color: "var(--accent-primary)" }} />
              <span className="text-[11px] font-mono font-bold" style={{ color: "var(--accent-primary)" }}>
                +{xpAwarded} XP
              </span>
            </div>
          )}
        </div>

        {/* Close */}
        <button
          onClick={dismiss}
          aria-label="Dismiss notification"
          className="shrink-0 text-muted-foreground hover:text-foreground transition-colors cursor-pointer p-1"
        >
          <X className="h-3.5 w-3.5" />
        </button>

        {/* Sharp countdown bar */}
        <div className="absolute bottom-0 left-0 right-0 h-0.5 bg-muted overflow-hidden">
          <div
            className="h-full"
            style={{
              backgroundColor: "var(--accent-primary)",
              animation: visible && !leaving ? "shrink 3.5s linear forwards" : "none",
            }}
          />
        </div>
      </div>

      <style jsx>{`
        @keyframes shrink {
          from { width: 100%; }
          to   { width: 0%; }
        }
      `}</style>
    </div>
  );
}
