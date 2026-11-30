"use client";

import React, { useEffect, useMemo, useState } from "react";
import { Lock, RotateCcw, Save } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { NumberStepper } from "@/components/ui/number-stepper";
import type { OrgSettingItemResponse } from "@/lib/types";

interface OrgSettingsTabProps {
  settingsList: OrgSettingItemResponse[];
  savingSettings: boolean;
  onSaveSettings: (updates: { key: string; value: any }[]) => Promise<void>;
}

export function OrgSettingsTab({
  settingsList,
  savingSettings,
  onSaveSettings,
}: OrgSettingsTabProps) {
  const [draftValues, setDraftValues] = useState<Record<string, any>>({});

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
          {settingsList.map((st, idx) => {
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
                          currentVal ? "bg-[var(--accent-primary)] text-black" : ""
                        }`}
                      >
                        {currentVal ? "Enabled" : "Disabled"}
                      </Button>
                    ) : st.key === "onboarding.access_approval_mode" ? (
                      <Select
                        value={String(currentVal)}
                        disabled={!canEdit || savingSettings}
                        onValueChange={(val) => handleDraftChange(st.key, val)}
                      >
                        <SelectTrigger className="h-8 w-48 text-xs font-mono rounded-none">
                          <SelectValue />
                        </SelectTrigger>
                        <SelectContent>
                          <SelectItem value="automatic">Automatic</SelectItem>
                          <SelectItem value="manual">Manual (Review Queue)</SelectItem>
                        </SelectContent>
                      </Select>
                    ) : st.key === "learning_paths.default_visibility" ? (
                      <Select
                        value={String(currentVal)}
                        disabled={!canEdit || savingSettings}
                        onValueChange={(val) => handleDraftChange(st.key, val)}
                      >
                        <SelectTrigger className="h-8 w-40 text-xs font-mono rounded-none">
                          <SelectValue />
                        </SelectTrigger>
                        <SelectContent>
                          <SelectItem value="public">Public</SelectItem>
                          <SelectItem value="private">Private</SelectItem>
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
                        min={1}
                        max={500}
                        onChange={(newVal) => handleDraftChange(st.key, newVal)}
                      />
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
          })}
        </div>
      </div>
    </div>
  );
}
