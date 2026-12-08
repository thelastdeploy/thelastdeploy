// web/frontend/components/org/tabs/curriculum-tab.tsx

"use client";

import React from "react";
import { ExternalLink, Layers, Plus, Power, ShieldCheck, ShieldOff, Trash2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { EmptyState } from "@/components/shared/empty-state";
import type { Module } from "@/lib/types";

interface OrgCurriculumTabProps {
  modules: Module[];
  loading: boolean;
  isPlatform?: boolean;
  canPublish?: boolean;
  canManageStatus?: boolean;
  canVerify?: boolean;
  canDelete?: boolean;
  updatingModuleId?: string | null;
  statusError?: string | null;
  onOpenAdoptModal: () => void;
  onViewModule: (moduleId: string) => void;
  onToggleActive?: (mod: Module) => void;
  onToggleVerify?: (mod: Module) => void;
  onRemoveModule: (moduleId: string) => void;
}

export function OrgCurriculumTab({
  modules,
  loading,
  isPlatform = false,
  canPublish = false,
  canManageStatus = false,
  canVerify = false,
  canDelete = false,
  updatingModuleId = null,
  statusError = null,
  onOpenAdoptModal,
  onViewModule,
  onToggleActive,
  onToggleVerify,
  onRemoveModule,
}: OrgCurriculumTabProps) {
  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h3 className="text-sm font-bold text-foreground">Curriculum Catalog</h3>
          <p className="text-xs text-muted-foreground">
            Manage verification and active availability for modules in this organization.
          </p>
        </div>
        {canPublish && (
          <Button
            size="sm"
            disabled={isPlatform}
            title={
              isPlatform
                ? "Platform organizations already host the official module library"
                : undefined
            }
            onClick={onOpenAdoptModal}
            className="rounded-none bg-[var(--accent-primary)] text-white dark:text-black hover:opacity-90 font-bold text-xs h-9 px-3.5 cursor-pointer gap-1.5 disabled:opacity-40 disabled:cursor-not-allowed"
          >
            <Plus className="h-4 w-4" />
            <span>Adopt Platform Module</span>
          </Button>
        )}
      </div>

      {statusError && (
        <div className="p-3 bg-red-500/10 border border-red-500/20 text-red-400 text-xs font-mono">
          {statusError}
        </div>
      )}

      {modules.length === 0 && !loading ? (
        <EmptyState
          icon={<Layers className="h-10 w-10" />}
          title="No modules in this workspace yet"
          description="Adopt official modules from the platform library or publish custom curriculum using the TLD CLI."
          action={
            canPublish ? (
              <Button
                size="sm"
                disabled={isPlatform}
                title={
                  isPlatform
                    ? "Platform organizations already host the official module library"
                    : undefined
                }
                onClick={onOpenAdoptModal}
                className="rounded-none bg-[var(--accent-primary)] text-white dark:text-black hover:opacity-90 font-bold text-xs h-9 px-3.5 cursor-pointer gap-1.5 disabled:opacity-40 disabled:cursor-not-allowed"
              >
                <Plus className="h-4 w-4" />
                <span>Browse &amp; Adopt Modules</span>
              </Button>
            ) : undefined
          }
        />
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 relative overflow-visible">
          {modules.map((mod, idx) => {
            const isLastRow = idx >= modules.length - (modules.length % 3 || 3);
            const isCol3 = (idx + 1) % 3 === 0;
            const isVerified = Boolean(mod.is_official_verified);
            const isActive = mod.is_active !== false && !String(mod.status || "").endsWith("_inactive");
            const isBusy = updatingModuleId === mod.id;

            return (
              <div key={mod.id} className="relative">
                <div className="p-6 flex flex-col justify-between gap-4 h-full">
                  <div className="space-y-2">
                    <div className="flex items-start justify-between gap-2">
                      <span className="text-[10px] font-mono px-2 py-0.5 rounded-none bg-muted font-bold text-muted-foreground">
                        {mod.topic || "devops"}
                      </span>
                      <div className="flex items-center gap-1.5">
                        <span
                          className={`text-[10px] font-mono font-bold px-2 py-0.5 rounded-none border ${
                            isActive
                              ? "bg-emerald-500/10 text-emerald-500 border-emerald-500/20"
                              : "bg-muted text-muted-foreground border-border"
                          }`}
                        >
                          {isActive ? "Active" : "Inactive"}
                        </span>
                        <span
                          className={`text-[10px] font-mono font-bold px-2 py-0.5 rounded-none border ${
                            isVerified
                              ? "bg-sky-500/10 text-sky-500 border-sky-500/20"
                              : "bg-amber-500/10 text-amber-500 border-amber-500/20"
                          }`}
                        >
                          {isVerified ? "Verified" : "Unverified"}
                        </span>
                      </div>
                    </div>
                    <h4 className="text-base font-bold leading-snug text-foreground">
                      {mod.title}
                    </h4>
                    <p className="text-xs text-muted-foreground line-clamp-2">
                      {mod.description || "No description provided."}
                    </p>
                  </div>

                  <div className="space-y-2.5 pt-3 border-t border-border/50">
                    <div className="flex items-center justify-between text-xs text-muted-foreground">
                      <div className="flex items-center gap-2 font-mono">
                        <span>{mod.total_sections} sections</span>
                        <span>•</span>
                        <span>{mod.difficulty || "intermediate"}</span>
                      </div>
                      <div className="flex items-center gap-1">
                        <Button
                          size="sm"
                          variant="ghost"
                          onClick={() => onViewModule(mod.id)}
                          className="h-7 px-2 text-xs rounded-none hover:text-[var(--accent-primary)] cursor-pointer"
                          title="View module syllabus"
                        >
                          <ExternalLink className="h-3.5 w-3.5" />
                        </Button>
                        {canDelete && (
                          <Button
                            size="sm"
                            variant="ghost"
                            onClick={() => onRemoveModule(mod.id)}
                            className="h-7 px-2 text-xs rounded-none text-red-500 hover:text-red-400 hover:bg-red-500/10 cursor-pointer"
                            title="Remove module from workspace"
                          >
                            <Trash2 className="h-3.5 w-3.5" />
                          </Button>
                        )}
                      </div>
                    </div>

                    {(canManageStatus || canVerify) && (
                      <div className="flex items-center gap-2 flex-wrap">
                        {canManageStatus && onToggleActive && (
                          <Button
                            size="sm"
                            variant="outline"
                            disabled={isBusy}
                            onClick={() => onToggleActive(mod)}
                            className="h-7 px-2.5 text-[11px] font-mono rounded-none border-border cursor-pointer gap-1 flex-1"
                          >
                            <Power className="h-3 w-3" />
                            <span>{isActive ? "Set Inactive" : "Set Active"}</span>
                          </Button>
                        )}
                        {canVerify && onToggleVerify && (
                          <Button
                            size="sm"
                            variant="outline"
                            disabled={isBusy}
                            onClick={() => onToggleVerify(mod)}
                            className={`h-7 px-2.5 text-[11px] font-mono rounded-none cursor-pointer gap-1 flex-1 ${
                              isVerified
                                ? "border-amber-500/30 text-amber-500 hover:bg-amber-500/10"
                                : "border-emerald-500/40 text-emerald-500 hover:bg-emerald-500/10"
                            }`}
                          >
                            {isVerified ? (
                              <>
                                <ShieldOff className="h-3 w-3" />
                                <span>Unverify</span>
                              </>
                            ) : (
                              <>
                                <ShieldCheck className="h-3 w-3" />
                                <span>Verify</span>
                              </>
                            )}
                          </Button>
                        )}
                      </div>
                    )}
                  </div>
                </div>
                {!isCol3 && <div className="matrix-line-v right-0 hidden lg:block" />}
                {!isLastRow && <div className="matrix-line-h bottom-0" />}
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
