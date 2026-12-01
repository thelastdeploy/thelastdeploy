// web/frontend/components/org/editors/editor-header.tsx

"use client";

import type { ReactNode } from "react";
import { ArrowLeft, RotateCcw, Save, Trash2 } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";

interface EditorHeaderProps {
  icon: ReactNode;
  title: string;
  subtitle: string;
  statusBadge?: string;
  isNew: boolean;
  canManage: boolean;
  hasChanges: boolean;
  saving: boolean;
  saveDisabled?: boolean;
  createLabel: string;
  deleteLabel?: string;
  onBack: () => void;
  onDelete?: () => void;
  onReset: () => void;
  onSave: () => void;
}

/** Sticky action header shared by organization resource editor pages. */
export function EditorHeader({
  icon,
  title,
  subtitle,
  statusBadge,
  isNew,
  canManage,
  hasChanges,
  saving,
  saveDisabled = false,
  createLabel,
  deleteLabel = "Delete",
  onBack,
  onDelete,
  onReset,
  onSave,
}: EditorHeaderProps) {
  return (
    <div className="border-b border-border bg-card/40 backdrop-blur-md sticky top-16 z-30">
      <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 py-4">
        <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-4">
          <div className="flex items-center gap-3">
            <Button
              variant="ghost"
              size="sm"
              onClick={onBack}
              className="rounded-none h-8 px-2 cursor-pointer -ml-2 text-muted-foreground hover:text-foreground"
            >
              <ArrowLeft className="h-4 w-4" />
            </Button>
            <div className="h-9 w-9 rounded-none bg-[var(--accent-primary)]/10 border border-[var(--accent-primary)]/30 flex items-center justify-center text-[var(--accent-primary)]">
              {icon}
            </div>
            <div>
              <h1 className="text-xl font-bold tracking-tight flex items-center gap-2">
                <span>{title}</span>
                {!isNew && statusBadge && (
                  <Badge
                    variant="outline"
                    className="text-[10px] font-mono uppercase rounded-none border-border"
                  >
                    {statusBadge}
                  </Badge>
                )}
              </h1>
              <p className="text-xs text-muted-foreground font-mono">{subtitle}</p>
            </div>
          </div>

          {canManage && (
            <div className="flex items-center gap-2.5">
              {!isNew && (
                <>
                  {onDelete && (
                    <Button
                      variant="outline"
                      size="sm"
                      onClick={onDelete}
                      disabled={saving}
                      className="h-9 px-3 text-xs font-semibold rounded-none border-border text-red-600 dark:text-red-400 hover:bg-red-500/10 cursor-pointer gap-1.5"
                    >
                      <Trash2 className="h-3.5 w-3.5" />
                      <span>{deleteLabel}</span>
                    </Button>
                  )}
                  <Button
                    variant="outline"
                    size="sm"
                    onClick={onReset}
                    disabled={!hasChanges || saving}
                    className="h-9 px-3.5 text-xs font-semibold rounded-none border-border cursor-pointer gap-1.5 disabled:opacity-40"
                  >
                    <RotateCcw className="h-3.5 w-3.5" />
                    <span>Reset</span>
                  </Button>
                </>
              )}
              <Button
                size="sm"
                onClick={onSave}
                disabled={saving || (!isNew && !hasChanges) || saveDisabled}
                className="h-9 px-4 text-xs font-bold rounded-none bg-[var(--accent-primary)] text-white dark:text-black hover:opacity-90 cursor-pointer gap-1.5 disabled:opacity-40"
              >
                <Save className="h-3.5 w-3.5" />
                <span>{saving ? "Saving..." : isNew ? createLabel : "Save Changes"}</span>
              </Button>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

