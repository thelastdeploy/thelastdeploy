// web/frontend/app/org/[slug]/cohorts/[cohortId]/page.tsx

"use client";

import { useEffect, useMemo, useState } from "react";
import { useParams, useRouter } from "next/navigation";
import { AlertCircle, GraduationCap } from "lucide-react";
import { useAuth } from "@/lib/auth";
import { api } from "@/lib/api";
import { hasOrgPerm } from "@/lib/auth/org-permissions";
import { AccessRestricted } from "@/components/shared/access-restricted";
import { ConfirmModal } from "@/components/shared/confirm-modal";
import { EditorHeader } from "@/components/org/editors/editor-header";
import { CohortDetailsForm } from "@/components/org/cohorts/cohort-details-form";
import { CohortLearningPathsCard } from "@/components/org/cohorts/cohort-learning-paths-card";
import { CohortRosterManager } from "@/components/org/cohorts/cohort-roster-manager";
import { InviteMemberModal } from "@/components/org/modals/invite-member-modal";
import type {
  CohortEnrollmentRequestResponse,
  CohortMemberResponse,
  CohortResponse,
  LearningPathResponse,
  OrganizationMemberResponse,
  OrganizationResponse,
  OrgRole,
} from "@/lib/types";

function toDateInputValue(iso?: string | null): string {
  if (!iso) return "";
  try {
    return new Date(iso).toISOString().slice(0, 10);
  } catch {
    return "";
  }
}

function buildCohortSnapshot(
  name: string,
  description: string,
  status: string,
  startsAt: string,
  endsAt: string,
  paths: number[]
): string {
  return JSON.stringify({
    n: name.trim(),
    d: description.trim(),
    st: status,
    s: startsAt,
    e: endsAt,
    paths: [...paths].sort(),
  });
}

export default function OrgCohortEditorPage() {
  const router = useRouter();
  const params = useParams();
  const orgSlug = (params?.slug as string) || "";
  const cohortIdParam = (params?.cohortId as string) || "";
  const isNew = cohortIdParam === "new";
  const targetCohortId = isNew ? null : parseInt(cohortIdParam, 10);

  const { user, loading: authLoading } = useAuth();

  const [org, setOrg] = useState<OrganizationResponse | null>(null);
  const [cohort, setCohort] = useState<CohortResponse | null>(null);
  const [allPaths, setAllPaths] = useState<LearningPathResponse[]>([]);
  const [roster, setRoster] = useState<CohortMemberResponse[]>([]);
  const [enrollmentRequests, setEnrollmentRequests] = useState<CohortEnrollmentRequestResponse[]>([]);
  const [orgMembers, setOrgMembers] = useState<OrganizationMemberResponse[]>([]);

  const [name, setName] = useState("");
  const [description, setDescription] = useState("");
  const [statusVal, setStatusVal] = useState("active");
  const [startsAt, setStartsAt] = useState("");
  const [endsAt, setEndsAt] = useState("");
  const [selectedPathIds, setSelectedPathIds] = useState<number[]>([]);

  const [initialSnapshot, setInitialSnapshot] = useState("");
  const [memberSearch, setMemberSearch] = useState("");
  const [addingUserId, setAddingUserId] = useState<number | null>(null);
  const [removingUserId, setRemovingUserId] = useState<number | null>(null);
  const [processingRequestId, setProcessingRequestId] = useState<number | null>(null);

  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const [orgRoles, setOrgRoles] = useState<OrgRole[]>([]);
  const [showInviteModal, setShowInviteModal] = useState(false);
  const [showDeleteConfirm, setShowDeleteConfirm] = useState(false);
  const [inviteEmail, setInviteEmail] = useState("");
  const [inviteRole, setInviteRole] = useState("Learner");
  const [inviteLoading, setInviteLoading] = useState(false);

  useEffect(() => {
    if (authLoading) return;
    if (!user) {
      router.push("/login");
      return;
    }
    if (!isNew && (targetCohortId === null || isNaN(targetCohortId))) {
      setError("Invalid cohort ID.");
      setLoading(false);
      return;
    }
    loadData();
  }, [authLoading, user?.id, orgSlug, cohortIdParam]);

  const loadData = async () => {
    setLoading(true);
    setError(null);
    try {
      const orgData = await api.getOrganization(orgSlug);
      const canView = hasOrgPerm(
        user,
        orgData,
        "cohorts.view",
        "cohorts.manage",
        "cohorts.members.manage"
      );
      if (!canView) {
        setError("Access Restricted: You do not have permission to view or manage cohorts.");
        return;
      }
      if (isNew && !hasOrgPerm(user, orgData, "cohorts.manage")) {
        setError("Access Restricted: Requires 'cohorts.manage' permission to create cohorts.");
        return;
      }
      setOrg(orgData);

      const canRoster = hasOrgPerm(user, orgData, "cohorts.members.manage", "cohorts.manage");
      const canInviteMembers = hasOrgPerm(user, orgData, "invitations.manage");
      const [cohortsData, pathsData, membersData, rolesData] = await Promise.all([
        api.getCohorts(orgSlug, true),
        api.getLearningPaths(orgSlug, true).catch(() => []),
        canRoster ? api.getOrganizationMembers(orgSlug).catch(() => []) : Promise.resolve([]),
        canInviteMembers ? api.getOrgRoles(orgSlug).catch(() => []) : Promise.resolve([]),
      ]);
      setAllPaths(pathsData);
      setOrgMembers(membersData);
      setOrgRoles(rolesData);

      if (isNew) {
        const today = new Date().toISOString().slice(0, 10);
        const nextMonth = new Date(Date.now() + 30 * 86400 * 1000).toISOString().slice(0, 10);
        setCohort(null);
        setName("");
        setDescription("");
        setStatusVal("active");
        setStartsAt(today);
        setEndsAt(nextMonth);
        setSelectedPathIds([]);
        setInitialSnapshot(buildCohortSnapshot("", "", "active", today, nextMonth, []));
      } else {
        const found = cohortsData.find((c) => c.id === targetCohortId);
        if (!found) {
          setError("Cohort not found in this organization.");
          return;
        }
        const sDate = toDateInputValue(found.starts_at);
        const eDate = toDateInputValue(found.ends_at);
        const validPathIds = new Set(pathsData.map((p) => p.id));
        const lps = (found.learning_paths || []).filter((id) => validPathIds.has(id));
        setCohort(found);
        setName(found.name);
        setDescription(found.description || "");
        setStatusVal(found.status);
        setStartsAt(sDate);
        setEndsAt(eDate);
        setSelectedPathIds(lps);
        setInitialSnapshot(
          buildCohortSnapshot(found.name, found.description || "", found.status, sDate, eDate, lps)
        );
        setRoster(await api.getCohortMembers(orgSlug, found.id).catch(() => []));
        if (canRoster) {
          setEnrollmentRequests(
            await api.getCohortEnrollmentRequests(orgSlug, found.id).catch(() => [])
          );
        }
      }
    } catch (err: any) {
      setError(err.message || "Failed to load cohort.");
    } finally {
      setLoading(false);
    }
  };

  const canManageCohorts = hasOrgPerm(user, org, "cohorts.manage");
  const canManageRoster = hasOrgPerm(user, org, "cohorts.members.manage", "cohorts.manage");
  const canInviteMembers = hasOrgPerm(user, org, "invitations.manage");

  const hasChanges = useMemo(
    () =>
      buildCohortSnapshot(name, description, statusVal, startsAt, endsAt, selectedPathIds) !==
      initialSnapshot,
    [name, description, statusVal, startsAt, endsAt, selectedPathIds, initialSnapshot]
  );

  const toggleLearningPath = (pathId: number) => {
    if (!canManageCohorts) return;
    setSelectedPathIds((prev) =>
      prev.includes(pathId) ? prev.filter((id) => id !== pathId) : [...prev, pathId]
    );
  };

  const handleReset = () => {
    if (!cohort) return;
    setName(cohort.name);
    setDescription(cohort.description || "");
    setStatusVal(cohort.status);
    setStartsAt(toDateInputValue(cohort.starts_at));
    setEndsAt(toDateInputValue(cohort.ends_at));
    setSelectedPathIds(cohort.learning_paths || []);
    setError(null);
  };

  const handleSave = async () => {
    if (!name.trim() || !startsAt || !endsAt) {
      setError("Cohort name, start date, and end date are required.");
      return;
    }
    if (selectedPathIds.length === 0) {
      setError("Select at least one learning path for this cohort.");
      return;
    }
    setSaving(true);
    setError(null);
    try {
      const payload = {
        name: name.trim(),
        description: description.trim() || undefined,
        status: statusVal,
        starts_at: new Date(startsAt).toISOString(),
        ends_at: new Date(endsAt).toISOString(),
        learning_paths: selectedPathIds,
      };
      if (isNew) {
        const created = await api.createCohort(orgSlug, payload);
        router.replace(`/org/${orgSlug}/cohorts/${created.id}`);
      } else if (cohort) {
        const updated = await api.updateCohort(orgSlug, cohort.id, payload);
        setCohort(updated);
        setInitialSnapshot(
          buildCohortSnapshot(
            updated.name,
            updated.description || "",
            updated.status,
            toDateInputValue(updated.starts_at),
            toDateInputValue(updated.ends_at),
            updated.learning_paths || []
          )
        );
      }
    } catch (err: any) {
      setError(err.message || "Failed to save cohort.");
    } finally {
      setSaving(false);
    }
  };

  const handleDeleteCohort = async () => {
    if (!cohort) return;
    setShowDeleteConfirm(false);
    setSaving(true);
    setError(null);
    try {
      await api.deleteCohort(orgSlug, cohort.id);
      router.push(`/org/${orgSlug}?tab=cohorts`);
    } catch (err: any) {
      setError(err.message || "Failed to delete cohort.");
      setSaving(false);
    }
  };

  const handleInviteStudent = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!cohort || !inviteEmail.trim()) return;
    setInviteLoading(true);
    setError(null);
    try {
      await api.createInvitation(
        {
          email: inviteEmail.trim(),
          role: inviteRole,
          cohort_id: cohort.id,
        },
        orgSlug
      );
      setInviteEmail("");
      setShowInviteModal(false);
    } catch (err: any) {
      setError(err.message || "Failed to send invitation.");
    } finally {
      setInviteLoading(false);
    }
  };

  const assignablePaths = useMemo(
    () => allPaths.filter((lp) => lp.status === "active" || selectedPathIds.includes(lp.id)),
    [allPaths, selectedPathIds]
  );

  const availableOrgMembers = useMemo(() => {
    const enrolledIds = new Set(roster.map((r) => r.user_id));
    const q = memberSearch.trim().toLowerCase();
    return orgMembers.filter((m) => {
      if (enrolledIds.has(m.user_id)) return false;
      if (!q) return true;
      return m.username.toLowerCase().includes(q) || m.email.toLowerCase().includes(q);
    });
  }, [orgMembers, roster, memberSearch]);

  const handleAddMember = async (userId: number) => {
    if (!cohort) return;
    setAddingUserId(userId);
    setError(null);
    try {
      const added = await api.addCohortMember(orgSlug, cohort.id, userId);
      setRoster((prev) => [...prev, added]);
    } catch (err: any) {
      setError(err.message || "Failed to add student to cohort.");
    } finally {
      setAddingUserId(null);
    }
  };

  const handleRemoveMember = async (userId: number) => {
    if (!cohort) return;
    setRemovingUserId(userId);
    setError(null);
    try {
      await api.removeCohortMember(orgSlug, cohort.id, userId);
      setRoster((prev) => prev.filter((r) => r.user_id !== userId));
    } catch (err: any) {
      setError(err.message || "Failed to remove student from cohort.");
    } finally {
      setRemovingUserId(null);
    }
  };

  const handleApproveRequest = async (requestId: number) => {
    if (!cohort) return;
    setProcessingRequestId(requestId);
    setError(null);
    try {
      await api.approveCohortEnrollmentRequest(orgSlug, cohort.id, requestId);
      setEnrollmentRequests((prev) => prev.filter((r) => r.id !== requestId));
      setRoster(await api.getCohortMembers(orgSlug, cohort.id).catch(() => roster));
    } catch (err: any) {
      setError(err.message || "Failed to approve request.");
    } finally {
      setProcessingRequestId(null);
    }
  };

  const handleRejectRequest = async (requestId: number) => {
    if (!cohort) return;
    setProcessingRequestId(requestId);
    setError(null);
    try {
      await api.rejectCohortEnrollmentRequest(orgSlug, cohort.id, requestId);
      setEnrollmentRequests((prev) => prev.filter((r) => r.id !== requestId));
    } catch (err: any) {
      setError(err.message || "Failed to reject request.");
    } finally {
      setProcessingRequestId(null);
    }
  };

  if (authLoading || loading) {
    return (
      <div className="min-h-[calc(100vh-64px)] flex items-center justify-center">
        <span className="text-muted-foreground text-sm font-mono">Loading cohort details...</span>
      </div>
    );
  }

  if (error && !org) {
    return (
      <AccessRestricted
        title="Access Denied"
        message={error}
        backHref={`/org/${orgSlug}?tab=cohorts`}
        backLabel="Return to Cohorts"
        icon={<AlertCircle className="h-7 w-7 text-destructive" />}
      />
    );
  }

  return (
    <div className="min-h-[calc(100vh-64px)] bg-background text-foreground pb-12">
      <EditorHeader
        icon={<GraduationCap className="h-4 w-4" />}
        title={isNew ? "Create Cohort" : cohort?.name || "Cohort"}
        subtitle={`${org?.name || ""} • ${isNew ? "New cohort" : `${roster.length} enrolled students`}`}
        statusBadge={statusVal}
        isNew={isNew}
        canManage={canManageCohorts}
        hasChanges={hasChanges}
        saving={saving}
        saveDisabled={!name.trim() || selectedPathIds.length === 0}
        createLabel="Create Cohort"
        deleteLabel="Delete"
        onBack={() => router.push(`/org/${orgSlug}?tab=cohorts`)}
        onDelete={() => setShowDeleteConfirm(true)}
        onReset={handleReset}
        onSave={handleSave}
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-6 space-y-6">
        {error && (
          <div className="p-3 bg-red-500/10 border border-red-500/20 text-red-400 text-xs font-mono">
            {error}
          </div>
        )}

        <CohortDetailsForm
          name={name}
          description={description}
          statusVal={statusVal}
          startsAt={startsAt}
          endsAt={endsAt}
          canManage={canManageCohorts}
          onNameChange={setName}
          onDescriptionChange={setDescription}
          onStatusChange={setStatusVal}
          onStartsAtChange={setStartsAt}
          onEndsAtChange={setEndsAt}
        />

        <CohortLearningPathsCard
          allPaths={assignablePaths}
          selectedPathIds={selectedPathIds}
          canManage={canManageCohorts}
          onTogglePath={toggleLearningPath}
        />

        {!isNew && (
          <CohortRosterManager
            orgName={org?.name}
            roster={roster}
            enrollmentRequests={enrollmentRequests}
            availableOrgMembers={availableOrgMembers}
            memberSearch={memberSearch}
            canManageRoster={canManageRoster}
            canInvite={canInviteMembers}
            addingUserId={addingUserId}
            removingUserId={removingUserId}
            processingRequestId={processingRequestId}
            onMemberSearchChange={setMemberSearch}
            onAddMember={handleAddMember}
            onRemoveMember={handleRemoveMember}
            onApproveRequest={handleApproveRequest}
            onRejectRequest={handleRejectRequest}
            onOpenInviteModal={() => setShowInviteModal(true)}
          />
        )}
      </div>

      {!isNew && cohort && (
        <>
          <InviteMemberModal
            isOpen={showInviteModal}
            orgName={org?.name || ""}
            inviteEmail={inviteEmail}
            inviteRole={inviteRole}
            inviteCohortId={cohort.id}
            inviteLoading={inviteLoading}
            orgRoles={orgRoles}
            cohorts={[cohort]}
            onClose={() => setShowInviteModal(false)}
            onEmailChange={setInviteEmail}
            onRoleChange={setInviteRole}
            onCohortChange={() => {}}
            onSubmit={handleInviteStudent}
          />
          <ConfirmModal
            isOpen={showDeleteConfirm}
            title="Delete Cohort"
            message={`Are you sure you want to permanently delete "${cohort.name}"? This will remove all cohort enrollments and cannot be undone.`}
            confirmText="Delete Cohort"
            type="danger"
            onConfirm={handleDeleteCohort}
            onCancel={() => setShowDeleteConfirm(false)}
          />
        </>
      )}
    </div>
  );
}
