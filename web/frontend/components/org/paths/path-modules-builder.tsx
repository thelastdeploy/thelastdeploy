// web/frontend/components/org/paths/path-modules-builder.tsx

"use client";

import { ArrowDown, ArrowUp, Layers, Plus, Search, X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import type { Module } from "@/lib/types";

interface PathModulesBuilderProps {
  orgName?: string;
  selectedModules: string[];
  moduleMap: Record<string, Module>;
  availableModules: Module[];
  moduleSearch: string;
  canManage: boolean;
  onModuleSearchChange: (value: string) => void;
  onAddModule: (modId: string) => void;
  onRemoveModule: (modId: string) => void;
  onMoveModule: (idx: number, delta: -1 | 1) => void;
}

/** Two-column ordered module sequence builder backed by the organization's curriculum. */
export function PathModulesBuilder({
  orgName,
  selectedModules,
  moduleMap,
  availableModules,
  moduleSearch,
  canManage,
  onModuleSearchChange,
  onAddModule,
  onRemoveModule,
  onMoveModule,
}: PathModulesBuilderProps) {
  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 relative overflow-visible">
      {canManage && <div className="matrix-line-v left-1/2 hidden lg:block" />}

      {/* Selected Ordered Modules */}
      <div className="lg:pr-6 pb-6 lg:pb-0 space-y-4">
        <div className="flex items-center justify-between">
          <div>
            <h2 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground flex items-center gap-2">
              <Layers className="h-3.5 w-3.5 text-[var(--accent-primary)]" /> Ordered Path Modules ({selectedModules.length})
            </h2>
            <p className="text-xs text-muted-foreground mt-0.5">
              Learners follow modules in this exact sequence.
            </p>
          </div>
        </div>

        {selectedModules.length === 0 ? (
          <div className="py-6 text-center text-xs font-mono text-muted-foreground">
            No modules added yet. Add modules from your organization&apos;s catalog.
          </div>
        ) : (
          <div className="relative">
            {selectedModules.map((modId, idx) => {
              const mod = moduleMap[modId];
              return (
                <div key={modId} className="relative py-1">
                  <div className="matrix-hover-cell flex items-center justify-between gap-3 p-3 text-xs">
                    <div className="flex items-center gap-3 min-w-0">
                      <span className="w-6 h-6 bg-muted/60 flex items-center justify-center font-mono text-[11px] font-bold shrink-0">
                        {idx + 1}
                      </span>
                      <div className="min-w-0">
                        <p className="font-bold text-foreground truncate">
                          {mod?.title || modId}
                        </p>
                        <p className="text-[11px] font-mono text-muted-foreground truncate">
                          {modId} {mod?.is_active === false ? "• inactive" : ""}
                        </p>
                      </div>
                    </div>
                    {canManage && (
                      <div className="flex items-center gap-1 shrink-0">
                        <Button
                          size="sm"
                          variant="ghost"
                          disabled={idx === 0}
                          onClick={() => onMoveModule(idx, -1)}
                          className="h-7 w-7 p-0 rounded-none cursor-pointer"
                          title="Move up"
                        >
                          <ArrowUp className="h-3.5 w-3.5" />
                        </Button>
                        <Button
                          size="sm"
                          variant="ghost"
                          disabled={idx === selectedModules.length - 1}
                          onClick={() => onMoveModule(idx, 1)}
                          className="h-7 w-7 p-0 rounded-none cursor-pointer"
                          title="Move down"
                        >
                          <ArrowDown className="h-3.5 w-3.5" />
                        </Button>
                        <Button
                          size="sm"
                          variant="ghost"
                          onClick={() => onRemoveModule(modId)}
                          className="h-7 w-7 p-0 rounded-none text-red-600 dark:text-red-400 hover:bg-red-500/10 cursor-pointer"
                          title="Remove from path"
                        >
                          <X className="h-3.5 w-3.5" />
                        </Button>
                      </div>
                    )}
                  </div>
                  {idx < selectedModules.length - 1 && <div className="matrix-line-h bottom-0" />}
                </div>
              );
            })}
          </div>
        )}
      </div>

      {/* Available Org Curriculum Modules */}
      {canManage && (
        <div className="lg:pl-6 pt-6 lg:pt-0 space-y-4 relative">
          <div className="matrix-line-h top-0 lg:hidden" />
          <div>
            <h2 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground">
              Organization Curriculum Modules
            </h2>
            <p className="text-xs text-muted-foreground mt-0.5">
              Only active modules in {orgName} can be added. Adopt platform modules in Curriculum first.
            </p>
          </div>

          <div className="relative">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-3.5 w-3.5 text-muted-foreground" />
            <Input
              value={moduleSearch}
              onChange={(e) => onModuleSearchChange(e.target.value)}
              placeholder="Search org modules..."
              className="pl-9 h-8 text-xs rounded-none bg-background"
            />
          </div>

          {availableModules.length === 0 ? (
            <div className="py-6 text-center text-xs font-mono text-muted-foreground">
              No additional active modules available in this organization&apos;s catalog.
            </div>
          ) : (
            <div className="relative max-h-80 overflow-y-auto">
              {availableModules.map((m, idx) => (
                <div key={m.id} className="relative py-1">
                  <div className="matrix-hover-cell flex items-center justify-between gap-3 p-3 text-xs">
                    <div className="min-w-0">
                      <p className="font-bold text-foreground truncate">{m.title}</p>
                      <p className="text-[11px] font-mono text-muted-foreground truncate">
                        {m.id} • {m.total_sections} sections
                      </p>
                    </div>
                    <Button
                      size="sm"
                      variant="outline"
                      onClick={() => onAddModule(m.id)}
                      className="h-7 px-2.5 text-xs font-semibold rounded-none cursor-pointer gap-1 shrink-0"
                    >
                      <Plus className="h-3 w-3" />
                      <span>Add</span>
                    </Button>
                  </div>
                  {idx < availableModules.length - 1 && <div className="matrix-line-h bottom-0" />}
                </div>
              ))}
            </div>
          )}
        </div>
      )}
    </div>
  );
}

