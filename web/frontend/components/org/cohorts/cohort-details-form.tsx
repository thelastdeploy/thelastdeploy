// web/frontend/components/org/cohorts/cohort-details-form.tsx

"use client";

import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

const COHORT_STATUSES = [
  { value: "active", label: "Active" },
  { value: "upcoming", label: "Upcoming" },
  { value: "inactive", label: "Inactive" },
  { value: "completed", label: "Completed" },
  { value: "archived", label: "Archived" },
];

interface CohortDetailsFormProps {
  name: string;
  description: string;
  statusVal: string;
  startsAt: string;
  endsAt: string;
  canManage: boolean;
  onNameChange: (value: string) => void;
  onDescriptionChange: (value: string) => void;
  onStatusChange: (value: string) => void;
  onStartsAtChange: (value: string) => void;
  onEndsAtChange: (value: string) => void;
}

/** Form section for cohort metadata, schedule dates, and status. */
export function CohortDetailsForm({
  name,
  description,
  statusVal,
  startsAt,
  endsAt,
  canManage,
  onNameChange,
  onDescriptionChange,
  onStatusChange,
  onStartsAtChange,
  onEndsAtChange,
}: CohortDetailsFormProps) {
  return (
    <div className="relative pb-6 space-y-4">
      <h2 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground">
        Cohort Configuration
      </h2>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <div className="space-y-1.5">
          <label className="text-xs font-semibold text-foreground">Cohort Name</label>
          <Input
            value={name}
            disabled={!canManage}
            onChange={(e) => onNameChange(e.target.value)}
            placeholder="e.g. Fall 2026 DevOps Cohort"
            className="rounded-none text-xs h-9"
          />
        </div>
        <div className="space-y-1.5">
          <label className="text-xs font-semibold text-foreground">Status</label>
          <Select value={statusVal} disabled={!canManage} onValueChange={onStatusChange}>
            <SelectTrigger className="rounded-none text-xs h-9">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              {COHORT_STATUSES.map((st) => (
                <SelectItem key={st.value} value={st.value}>
                  {st.label}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>
        <div className="space-y-1.5">
          <label className="text-xs font-semibold text-foreground">Start Date</label>
          <Input
            type="date"
            value={startsAt}
            disabled={!canManage}
            onChange={(e) => onStartsAtChange(e.target.value)}
            className="rounded-none text-xs h-9"
          />
        </div>
        <div className="space-y-1.5">
          <label className="text-xs font-semibold text-foreground">End Date</label>
          <Input
            type="date"
            value={endsAt}
            disabled={!canManage}
            onChange={(e) => onEndsAtChange(e.target.value)}
            className="rounded-none text-xs h-9"
          />
        </div>
        <div className="space-y-1.5 md:col-span-2">
          <label className="text-xs font-semibold text-foreground">Description (Optional)</label>
          <Input
            value={description}
            disabled={!canManage}
            onChange={(e) => onDescriptionChange(e.target.value)}
            placeholder="Brief overview of the cohort schedule or focus"
            className="rounded-none text-xs h-9"
          />
        </div>
      </div>
      <div className="matrix-line-h bottom-0" />
    </div>
  );
}

