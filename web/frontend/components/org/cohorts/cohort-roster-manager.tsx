// web/frontend/components/org/cohorts/cohort-roster-manager.tsx

"use client";

import { Check, Mail, Plus, Search, UserMinus, Users, X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import type {
  CohortEnrollmentRequestResponse,
  CohortMemberResponse,
  OrganizationMemberResponse,
} from "@/lib/types";

interface CohortRosterManagerProps {
  orgName?: string;
  roster: CohortMemberResponse[];
  enrollmentRequests?: CohortEnrollmentRequestResponse[];
  availableOrgMembers: OrganizationMemberResponse[];
  memberSearch: string;
  canManageRoster: boolean;
  canInvite?: boolean;
  addingUserId: number | null;
  removingUserId: number | null;
  processingRequestId?: number | null;
  onMemberSearchChange: (value: string) => void;
  onAddMember: (userId: number) => void;
  onRemoveMember: (userId: number) => void;
  onApproveRequest?: (requestId: number) => void;
  onRejectRequest?: (requestId: number) => void;
  onOpenInviteModal?: () => void;
}

/** Two-column panel to inspect enrolled cohort students and add/remove organization members. */
export function CohortRosterManager({
  orgName,
  roster,
  enrollmentRequests = [],
  availableOrgMembers,
  memberSearch,
  canManageRoster,
  canInvite = false,
  addingUserId,
  removingUserId,
  processingRequestId = null,
  onMemberSearchChange,
  onAddMember,
  onRemoveMember,
  onApproveRequest,
  onRejectRequest,
  onOpenInviteModal,
}: CohortRosterManagerProps) {
  return (
    <div className="relative pt-6">
      <div className="matrix-line-h top-0" />
      <div className="grid grid-cols-1 lg:grid-cols-2 relative overflow-visible">
        {canManageRoster && <div className="matrix-line-v left-1/2 hidden lg:block" />}

        {/* Enrolled Students */}
        <div className="lg:pr-6 pb-6 lg:pb-0 space-y-4">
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
            <div className="py-6 text-center text-xs font-mono text-muted-foreground">
              No students enrolled in this cohort yet.
            </div>
          ) : (
            <div className="relative max-h-80 overflow-y-auto">
              {roster.map((student, idx) => (
                <div key={student.user_id} className="relative py-1">
                  <div className="matrix-hover-cell flex items-center justify-between gap-3 p-3 text-xs">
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
                  {idx < roster.length - 1 && <div className="matrix-line-h bottom-0" />}
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Add Existing Org Members */}
        {canManageRoster && (
          <div className="lg:pl-6 pt-6 lg:pt-0 space-y-4 relative">
            <div className="matrix-line-h top-0 lg:hidden" />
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
              <div className="py-6 text-center text-xs font-mono text-muted-foreground">
                All matching organization members are already enrolled.
              </div>
            ) : (
              <div className="relative max-h-64 overflow-y-auto">
                {availableOrgMembers.map((m, idx) => (
                  <div key={m.user_id} className="relative py-1">
                    <div className="matrix-hover-cell flex items-center justify-between gap-3 p-3 text-xs">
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
                    {idx < availableOrgMembers.length - 1 && (
                      <div className="matrix-line-h bottom-0" />
                    )}
                  </div>
                ))}
              </div>
            )}
          </div>
        )}
      </div>

      {/* Pending Enrollment Requests */}
      {canManageRoster && enrollmentRequests.length > 0 && (
        <div className="relative pt-6 mt-6">
          <div className="matrix-line-h top-0" />
          <h2 className="text-xs font-mono font-bold uppercase tracking-wider text-muted-foreground mb-3">
            Pending Enrollment Requests ({enrollmentRequests.length})
          </h2>
          <div className="relative">
            {enrollmentRequests.map((req, idx) => (
              <div key={req.id} className="relative py-1">
                <div className="matrix-hover-cell flex items-center justify-between gap-3 p-3 text-xs">
                  <div className="min-w-0">
                    <p className="font-bold text-foreground truncate">{req.username}</p>
                    <p className="text-[11px] font-mono text-muted-foreground truncate">
                      {req.email} • requested {new Date(req.created_at).toLocaleDateString()}
                    </p>
                  </div>
                  <div className="flex items-center gap-1.5 shrink-0">
                    <Button
                      size="sm"
                      variant="outline"
                      disabled={processingRequestId === req.id}
                      onClick={() => onApproveRequest?.(req.id)}
                      className="h-7 px-2.5 text-xs font-semibold rounded-none text-emerald-600 dark:text-emerald-400 border-emerald-500/30 hover:bg-emerald-500/10 cursor-pointer gap-1"
                    >
                      <Check className="h-3 w-3" />
                      <span>Approve</span>
                    </Button>
                    <Button
                      size="sm"
                      variant="ghost"
                      disabled={processingRequestId === req.id}
                      onClick={() => onRejectRequest?.(req.id)}
                      className="h-7 px-2 text-xs text-red-600 dark:text-red-400 hover:bg-red-500/10 rounded-none cursor-pointer gap-1"
                    >
                      <X className="h-3 w-3" />
                      <span>Reject</span>
                    </Button>
                  </div>
                </div>
                {idx < enrollmentRequests.length - 1 && <div className="matrix-line-h bottom-0" />}
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}

