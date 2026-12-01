// web/frontend/components/org/cohorts/cohort-roster-manager.tsx

"use client";

import { Mail, Plus, Search, UserMinus, Users } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import type { CohortMemberResponse, OrganizationMemberResponse } from "@/lib/types";

interface CohortRosterManagerProps {
  orgName?: string;
  roster: CohortMemberResponse[];
  availableOrgMembers: OrganizationMemberResponse[];
  memberSearch: string;
  canManageRoster: boolean;
  canInvite?: boolean;
  addingUserId: number | null;
  removingUserId: number | null;
  onMemberSearchChange: (value: string) => void;
  onAddMember: (userId: number) => void;
  onRemoveMember: (userId: number) => void;
  onOpenInviteModal?: () => void;
}

/** Two-column panel to inspect enrolled cohort students and add/remove organization members. */
export function CohortRosterManager({
  orgName,
  roster,
  availableOrgMembers,
  memberSearch,
  canManageRoster,
  canInvite = false,
  addingUserId,
  removingUserId,
  onMemberSearchChange,
  onAddMember,
  onRemoveMember,
  onOpenInviteModal,
}: CohortRosterManagerProps) {
  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      {/* Enrolled Students */}
      <div className="border border-border bg-card p-5 space-y-4">
        <div className="flex items-center justify-between gap-2">
          <h2 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground flex items-center gap-2">
            <Users className="h-3.5 w-3.5 text-[var(--accent-primary)]" /> Enrolled Students ({roster.length})
          </h2>
          {canInvite && onOpenInviteModal && (
            <Button
              size="sm"
              variant="outline"
              onClick={onOpenInviteModal}
              className="h-7 px-2.5 text-xs font-semibold rounded-none cursor-pointer gap-1.5"
            >
              <Mail className="h-3.5 w-3.5" />
              <span>Invite Student</span>
            </Button>
          )}
        </div>

        {roster.length === 0 ? (
          <div className="p-6 text-center text-xs font-mono text-muted-foreground border border-border/60">
            No students enrolled in this cohort yet.
          </div>
        ) : (
          <div className="border border-border divide-y divide-border max-h-80 overflow-y-auto">
            {roster.map((student) => (
              <div
                key={student.user_id}
                className="flex items-center justify-between gap-3 p-3 text-xs"
              >
                <div className="min-w-0">
                  <p className="font-bold text-foreground truncate">{student.username}</p>
                  <p className="text-[11px] font-mono text-muted-foreground truncate">
                    {student.email} • {student.total_xp} XP
                  </p>
                </div>
                {canManageRoster && (
                  <Button
                    size="sm"
                    variant="ghost"
                    disabled={removingUserId === student.user_id}
                    onClick={() => onRemoveMember(student.user_id)}
                    className="h-7 px-2 text-xs text-red-600 dark:text-red-400 hover:bg-red-500/10 rounded-none cursor-pointer gap-1"
                  >
                    <UserMinus className="h-3.5 w-3.5" />
                    <span>Remove</span>
                  </Button>
                )}
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Add Existing Org Members */}
      {canManageRoster && (
        <div className="border border-border bg-card p-5 space-y-4">
          <div>
            <h2 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground">
              Add Organization Members
            </h2>
            <p className="text-xs text-muted-foreground mt-0.5">
              Enroll existing members of {orgName} directly into this cohort.
            </p>
          </div>

          <div className="relative">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-3.5 w-3.5 text-muted-foreground" />
            <Input
              value={memberSearch}
              onChange={(e) => onMemberSearchChange(e.target.value)}
              placeholder="Search org members by name or email..."
              className="pl-9 h-8 text-xs rounded-none bg-background"
            />
          </div>

          {availableOrgMembers.length === 0 ? (
            <div className="p-6 text-center text-xs font-mono text-muted-foreground border border-border/60">
              All matching organization members are already enrolled.
            </div>
          ) : (
            <div className="border border-border divide-y divide-border max-h-64 overflow-y-auto">
              {availableOrgMembers.map((m) => (
                <div
                  key={m.user_id}
                  className="flex items-center justify-between gap-3 p-3 text-xs"
                >
                  <div className="min-w-0">
                    <p className="font-bold text-foreground truncate">{m.username}</p>
                    <p className="text-[11px] font-mono text-muted-foreground truncate">
                      {m.email}
                    </p>
                  </div>
                  <Button
                    size="sm"
                    variant="outline"
                    disabled={addingUserId === m.user_id}
                    onClick={() => onAddMember(m.user_id)}
                    className="h-7 px-2.5 text-xs font-semibold rounded-none cursor-pointer gap-1"
                  >
                    <Plus className="h-3 w-3" />
                    <span>{addingUserId === m.user_id ? "Adding..." : "Add"}</span>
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

