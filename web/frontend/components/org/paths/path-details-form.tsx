// web/frontend/components/org/paths/path-details-form.tsx

"use client";

import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

interface PathDetailsFormProps {
  name: string;
  slug: string;
  description: string;
  visibility: string;
  statusVal: string;
  isNew: boolean;
  canManage: boolean;
  onNameChange: (value: string) => void;
  onSlugChange: (value: string) => void;
  onDescriptionChange: (value: string) => void;
  onVisibilityChange: (value: string) => void;
  onStatusChange: (value: string) => void;
}

/** Form section for learning path metadata, slug, status, and visibility. */
export function PathDetailsForm({
  name,
  slug,
  description,
  visibility,
  statusVal,
  isNew,
  canManage,
  onNameChange,
  onSlugChange,
  onDescriptionChange,
  onVisibilityChange,
  onStatusChange,
}: PathDetailsFormProps) {
  return (
    <div className="relative pb-6 space-y-4">
      <h2 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground">
        Path Details
      </h2>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <div className="space-y-1.5">
          <label className="text-xs font-semibold text-foreground">Path Name</label>
          <Input
            value={name}
            disabled={!canManage}
            onChange={(e) => onNameChange(e.target.value)}
            placeholder="e.g. Cloud Infrastructure Foundations"
            className="rounded-none text-xs h-9"
          />
        </div>
        <div className="space-y-1.5">
          <label className="text-xs font-semibold text-foreground">Slug</label>
          <Input
            value={slug}
            disabled={!isNew || !canManage}
            onChange={(e) => onSlugChange(e.target.value)}
            placeholder="cloud-infrastructure-foundations"
            className="rounded-none text-xs h-9 font-mono"
          />
        </div>
        <div className="space-y-1.5">
          <label className="text-xs font-semibold text-foreground">Status</label>
          <Select value={statusVal} disabled={!canManage} onValueChange={onStatusChange}>
            <SelectTrigger className="rounded-none text-xs h-9">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="active">Active</SelectItem>
              <SelectItem value="inactive">Inactive</SelectItem>
              <SelectItem value="archived">Archived</SelectItem>
            </SelectContent>
          </Select>
        </div>
        <div className="space-y-1.5">
          <label className="text-xs font-semibold text-foreground">Visibility</label>
          <Select value={visibility} disabled={!canManage} onValueChange={onVisibilityChange}>
            <SelectTrigger className="rounded-none text-xs h-9">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="public">Public (All Org Members)</SelectItem>
              <SelectItem value="private">Private (Assigned Cohorts Only)</SelectItem>
            </SelectContent>
          </Select>
        </div>
        <div className="space-y-1.5 md:col-span-2">
          <label className="text-xs font-semibold text-foreground">Description (Optional)</label>
          <Input
            value={description}
            disabled={!canManage}
            onChange={(e) => onDescriptionChange(e.target.value)}
            placeholder="Describe what learners will master in this learning path"
            className="rounded-none text-xs h-9"
          />
        </div>
      </div>
      <div className="matrix-line-h bottom-0" />
    </div>
  );
}

