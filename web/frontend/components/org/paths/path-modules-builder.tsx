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
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      {/* Selected Ordered Modules */}
      <div className="border border-border bg-card p-5 space-y-4">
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
          <div className="p-6 text-center text-xs font-mono text-muted-foreground border border-border/60">
            No modules added yet. Add modules from your organization&apos;s catalog.
          </div>
        ) : (
          <div className="border border-border divide-y divide-border">
            {selectedModules.map((modId, idx) => {
              const mod = moduleMap[modId];
              return (
                <div
                  key={modId}
                  className="flex items-center justify-between gap-3 p-3 text-xs"
                >
                  <div className="flex items-center gap-3 min-w-0">
                    <span className="w-6 h-6 border border-border bg-muted/40 flex items-center justify-center font-mono text-[11px] font-bold shrink-0">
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
              );
            })}
          </div>
        )}
      </div>

      {/* Available Org Curriculum Modules */}
      {canManage && (
        <div className="border border-border bg-card p-5 space-y-4">
          <div>
            <h2 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground">
              Organization Curriculum Modules
            </h2>
            <p className="text-xs text-muted-foreground mt-0.5">
              Only modules adopted or published in {orgName} can be added. Adopt platform modules in Curriculum first.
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
            <div className="p-6 text-center text-xs font-mono text-muted-foreground border border-border/60">
              No additional modules available in this organization&apos;s catalog.
            </div>
          ) : (
            <div className="border border-border divide-y divide-border max-h-80 overflow-y-auto">
              {availableModules.map((m) => (
                <div
                  key={m.id}
                  className="flex items-center justify-between gap-3 p-3 text-xs"
                >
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
              ))}
            </div>
          )}
        </div>
      )}
    </div>
  );
}

