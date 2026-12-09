"use client";

import React, { useEffect, useMemo, useState } from "react";
import { Lock, Plus, RotateCcw, Save, X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { NumberStepper } from "@/components/ui/number-stepper";
import type { OrgSettingItemResponse } from "@/lib/types";

interface OrgSettingsTabProps {
  settingsList: OrgSettingItemResponse[];
  loading?: boolean;
  savingSettings: boolean;
  activeCohortsCount?: number;
  onSaveSettings: (updates: { key: string; value: any }[]) => Promise<void>;
}

const SETTING_VALUE_LABELS: Record<string, string> = {
  automatic: "Automatic",
  manual: "Manual (Review Queue)",
  public: "Public",
  private: "Private",
  all_active: "All Active",
  enrolled_cohorts: "Enrolled Cohorts Only",
  enrolled_only: "Enrolled Only",
};

function formatSettingOptionLabel(val: unknown): string {
  const str = String(val);
  return SETTING_VALUE_LABELS[str] || str.replace(/_/g, " ");
}

export function OrgSettingsTab({
  settingsList,
  loading = false,
  savingSettings,
  activeCohortsCount = 0,
  onSaveSettings,
}: OrgSettingsTabProps) {
  const [draftValues, setDraftValues] = useState<Record<string, any>>({});
  const [listInputs, setListInputs] = useState<Record<string, string>>({});

  useEffect(() => {
    const initial: Record<string, any> = {};
    settingsList.forEach((st) => {
      initial[st.key] = st.value;
    });
    setDraftValues(initial);
  }, [settingsList]);

  const modifiedKeys = useMemo(() => {
    const keys = new Set<string>();
    settingsList.forEach((st) => {
      if (
        st.key in draftValues &&
        JSON.stringify(draftValues[st.key]) !== JSON.stringify(st.value)
      ) {
        keys.add(st.key);
      }
    });
    return keys;
  }, [settingsList, draftValues]);

  const hasChanges = modifiedKeys.size > 0;

  const handleDraftChange = (key: string, value: any) => {
    setDraftValues((prev) => ({ ...prev, [key]: value }));
  };

  const handleReset = () => {
    const reset: Record<string, any> = {};
    settingsList.forEach((st) => {
      reset[st.key] = st.value;
    });
    setDraftValues(reset);
  };

  const handleSave = async () => {
    if (!hasChanges || savingSettings) return;
    const updates = settingsList
      .filter((st) => modifiedKeys.has(st.key))
      .map((st) => ({ key: st.key, value: draftValues[st.key] }));
    await onSaveSettings(updates);
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h3 className="text-base font-semibold text-foreground">Organization Configuration</h3>
          <p className="text-xs text-muted-foreground">
            Configure values for settings enabled by The Last Deploy platform. Your role determines
            which settings you can edit.
          </p>
        </div>

        <div className="flex items-center gap-2.5 shrink-0">
          {hasChanges && (
            <span className="text-xs font-mono font-semibold text-amber-500 hidden sm:inline mr-1">
              Unsaved edits
            </span>
          )}
          <Button
            type="button"
            variant="outline"
            size="sm"
            onClick={handleReset}
            disabled={!hasChanges || savingSettings}
            className="h-9 px-3.5 text-xs font-semibold text-muted-foreground hover:text-foreground rounded-none border-border cursor-pointer gap-1.5 disabled:opacity-40 disabled:cursor-not-allowed"
          >
            <RotateCcw className="h-3.5 w-3.5" />
            <span>Reset</span>
          </Button>
          <Button
            type="button"
            size="sm"
            onClick={handleSave}
            disabled={!hasChanges || savingSettings}
            className="h-9 px-3.5 text-xs font-bold rounded-none bg-[var(--accent-primary)] text-white dark:text-black hover:opacity-90 cursor-pointer gap-1.5 disabled:opacity-40 disabled:cursor-not-allowed"
          >
            <Save className="h-3.5 w-3.5" />
            <span>{savingSettings ? "Saving..." : "Save Changes"}</span>
          </Button>
        </div>
      </div>

      <div className="relative overflow-visible">
        <div className="flex flex-col relative">
          {loading && settingsList.length === 0 ? (
            <div className="py-12 text-center text-muted-foreground text-xs font-mono">
              Loading organization settings...
            </div>
          ) : settingsList.length === 0 ? (
            <div className="py-12 text-center text-muted-foreground text-xs font-mono">
              No organization settings are enabled for this workspace.
            </div>
          ) : (
            settingsList.map((st, idx) => {
            const canEdit = st.can_edit !== false;
            const isLast = idx === settingsList.length - 1;
            const currentVal = st.key in draftValues ? draftValues[st.key] : st.value;
            const isModified = modifiedKeys.has(st.key);

            return (
              <div key={st.key} className="relative">
                <div
                  className="py-5 px-4 flex flex-col sm:flex-row sm:items-center justify-between gap-4 transition-all duration-150"
                  style={{
                    boxShadow: isModified ? "inset 0 0 0 2px #f59e0b" : "none",
                    backgroundColor: isModified ? "rgba(245, 158, 11, 0.06)" : "transparent",
                  }}
                >
                  <div>
                    <div className="flex items-center gap-2 flex-wrap">
                      <h4 className="font-medium text-sm font-mono text-foreground">{st.key}</h4>
                      <span className="text-[10px] uppercase font-mono px-2 py-0.5 bg-muted text-muted-foreground">
                        {st.category}
                      </span>
                      {isModified && (
                        <span className="text-[10px] font-mono text-amber-500 font-semibold">
                          • Modified
                        </span>
                      )}
                      {!canEdit && (
                        <span className="inline-flex items-center gap-1 text-[10px] font-mono px-2 py-0.5 bg-amber-500/10 text-amber-500 border border-amber-500/20">
                          <Lock className="h-2.5 w-2.5" />
                          Requires {st.required_permission || "settings.content.manage"}
                        </span>
                      )}
                    </div>
                    <p className="text-xs text-muted-foreground mt-1">{st.description}</p>
                  </div>

                  <div className="shrink-0 flex items-center gap-2">
                    {st.data_type === "boolean" ? (
                      <Button
                        size="sm"
                        variant={currentVal ? "default" : "outline"}
                        disabled={!canEdit || savingSettings}
                        onClick={() => handleDraftChange(st.key, !currentVal)}
                        className={`rounded-none text-xs font-bold h-8 cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed ${
                          currentVal ? "bg-[var(--accent-primary)] text-white dark:text-black" : ""
                        }`}
                      >
                        {currentVal ? "Enabled" : "Disabled"}
                      </Button>
                    ) : st.allowed_values && st.allowed_values.length > 0 ? (
                      <Select
                        value={String(currentVal)}
                        disabled={!canEdit || savingSettings}
                        onValueChange={(val) => handleDraftChange(st.key, val)}
                      >
                        <SelectTrigger className="h-8 w-52 text-xs font-mono rounded-none">
                          <SelectValue />
                        </SelectTrigger>
                        <SelectContent>
                          {st.allowed_values.map((opt) => (
                            <SelectItem key={String(opt)} value={String(opt)}>
                              {formatSettingOptionLabel(opt)}
                            </SelectItem>
                          ))}
                        </SelectContent>
                      </Select>
                    ) : st.data_type === "integer" ? (
                      <NumberStepper
                        value={
                          typeof currentVal === "number"
                            ? currentVal
                            : parseInt(String(currentVal), 10) || 0
                        }
                        disabled={!canEdit || savingSettings}
                        unit={st.key.includes("days") ? "days" : ""}
                        min={st.key === "cohorts.max_active_cohorts" ? Math.max(1, activeCohortsCount) : 1}
                        max={500}
                        onChange={(newVal) => handleDraftChange(st.key, newVal)}
                      />
                    ) : st.data_type === "list" ? (
                      <div className="flex flex-col items-end gap-2 max-w-sm">
                        <div className="flex flex-wrap justify-end gap-1.5">
                          {(Array.isArray(currentVal) ? currentVal : []).length === 0 ? (
                            <span className="text-xs font-mono text-muted-foreground">No domains configured</span>
                          ) : (
                            (currentVal as string[]).map((item) => (
                              <span
                                key={item}
                                className="inline-flex items-center gap-1.5 px-2 py-1 bg-muted/60 border border-border text-xs font-mono text-foreground"
                              >
                                <span>{item}</span>
                                {canEdit && (
                                  <button
                                    type="button"
                                    disabled={savingSettings}
                                    onClick={() =>
                                      handleDraftChange(
                                        st.key,
                                        (currentVal as string[]).filter((d) => d !== item)
                                      )
                                    }
                                    className="text-muted-foreground hover:text-destructive cursor-pointer"
                                    aria-label={`Remove ${item}`}
                                  >
                                    <X className="h-3 w-3" />
                                  </button>
                                )}
                              </span>
                            ))
                          )}
                        </div>
                        {canEdit && (
                          <div className="flex items-center gap-1.5">
                            <Input
                              value={listInputs[st.key] || ""}
                              onChange={(e) =>
                                setListInputs((prev) => ({ ...prev, [st.key]: e.target.value }))
                              }
                              onKeyDown={(e) => {
                                if (e.key === "Enter") {
                                  e.preventDefault();
                                  const raw = (listInputs[st.key] || "").trim().toLowerCase();
                                  if (!raw) return;
                                  const existing = Array.isArray(currentVal) ? currentVal : [];
                                  const next = Array.from(
                                    new Set([
                                      ...existing,
                                      ...raw.split(",").map((s) => s.trim()).filter(Boolean),
                                    ])
                                  );
                                  handleDraftChange(st.key, next);
                                  setListInputs((prev) => ({ ...prev, [st.key]: "" }));
                                }
                              }}
                              placeholder="e.g. apex.edu"
                              disabled={savingSettings}
                              className="h-8 w-44 text-xs font-mono rounded-none"
                            />
                            <Button
                              type="button"
                              size="sm"
                              variant="outline"
                              disabled={savingSettings || !(listInputs[st.key] || "").trim()}
                              onClick={() => {
                                const raw = (listInputs[st.key] || "").trim().toLowerCase();
                                if (!raw) return;
                                const existing = Array.isArray(currentVal) ? currentVal : [];
                                const next = Array.from(
                                  new Set([
                                    ...existing,
                                    ...raw.split(",").map((s) => s.trim()).filter(Boolean),
                                  ])
                                );
                                handleDraftChange(st.key, next);
                                setListInputs((prev) => ({ ...prev, [st.key]: "" }));
                              }}
                              className="h-8 px-2.5 text-xs font-mono rounded-none cursor-pointer gap-1"
                            >
                              <Plus className="h-3 w-3" />
                              <span>Add</span>
                            </Button>
                          </div>
                        )}
                      </div>
                    ) : (
                      <span className="font-mono text-xs text-foreground">
                        {JSON.stringify(currentVal)}
                      </span>
                    )}
                  </div>
                </div>
                {!isLast && <div className="matrix-line-h bottom-0" />}
              </div>
            );
          })
          )}
        </div>
      </div>
    </div>
  );
}
