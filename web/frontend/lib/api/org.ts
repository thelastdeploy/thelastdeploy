import type {
  AccessRequestResponse,
  AnalyticsOverviewResponse,
  AnalyticsTrendsResponse,
  AuditLogResponse,
  CohortAnalyticsItem,
  CohortDetailAnalyticsResponse,
  CohortEnrollmentRequestResponse,
  CohortMemberResponse,
  CohortResponse,
  ContentAnalyticsResponse,
  InvitationResponse,
  InvitationStatsResponse,
  LearnerAnalyticsItem,
  LearnerDetailAnalyticsResponse,
  LearningPathResponse,
  Module,
  OrganizationMemberResponse,
  OrganizationResponse,
  OrgPermissionItem,
  OrgRole,
  OrgRoleCreateRequest,
  OrgRoleUpdateRequest,
  OrgSettingItemResponse,
  PathAnalyticsItem,
  PathDetailAnalyticsResponse,
  XpAnalyticsResponse,
} from "../types";
import { clearDashboardCache } from "../dashboard/use-dashboard-cache";
import { clearModulesMemoryCache } from "@/hooks/use-modules";
import { getApiBaseUrl, getStoredSelectedOrg, getToken, request, requestBlob } from "./client";

function orgHeader(orgSlug?: string): Record<string, string> | undefined {
  return orgSlug ? { "X-Organization-Slug": orgSlug, "X-Organization": orgSlug } : undefined;
}

export const orgApi = {
  getOrganizations: (includeSuspended: boolean = false) =>
    request<OrganizationResponse[]>(`/organizations${includeSuspended ? "?include_suspended=true" : ""}`),

  createOrganization: (data: { name: string; slug: string; type?: string; domains?: string[] }) =>
    request<OrganizationResponse>("/organizations", {
      method: "POST",
      body: JSON.stringify(data),
    }),

  setSelectedOrg: (slug: string) => {
    if (typeof window !== "undefined") {
      const current = localStorage.getItem("selected_org");
      if (current === slug) return;
      localStorage.setItem("selected_org", slug);
      clearDashboardCache();
      clearModulesMemoryCache();
      window.dispatchEvent(new Event("tld:workspace-changed"));
    }
  },

  clearSelectedOrg: () => {
    if (typeof window !== "undefined") {
      localStorage.removeItem("selected_org");
      clearDashboardCache();
      clearModulesMemoryCache();
      window.dispatchEvent(new Event("tld:workspace-changed"));
    }
  },

  getSelectedOrg: (): string | null => getStoredSelectedOrg(),

  batchUpdateMemberRoles: (orgSlug: string, updates: { user_id: number; role: string }[]) =>
    request<{ detail: string }>(`/organizations/${orgSlug}/members/roles/batch`, {
      method: "PATCH",
      body: JSON.stringify({ updates }),
    }),

  bulkRemoveMembers: (orgSlug: string, userIds: number[]) =>
    request<{ detail: string }>(`/organizations/${orgSlug}/members/bulk-remove`, {
      method: "POST",
      body: JSON.stringify({ user_ids: userIds }),
    }),

  getOrgPermissions: (orgSlug: string) =>
    request<OrgPermissionItem[]>(`/organizations/${orgSlug}/permissions`),

  getOrgRoles: (orgSlug: string) =>
    request<OrgRole[]>(`/organizations/${orgSlug}/roles`),

  createOrgRole: (orgSlug: string, data: OrgRoleCreateRequest) =>
    request<OrgRole>(`/organizations/${orgSlug}/roles`, {
      method: "POST",
      body: JSON.stringify(data),
    }),

  updateOrgRole: (orgSlug: string, roleId: number, data: OrgRoleUpdateRequest) =>
    request<OrgRole>(`/organizations/${orgSlug}/roles/${roleId}`, {
      method: "PATCH",
      body: JSON.stringify(data),
    }),

  deleteOrgRole: (orgSlug: string, roleId: number) =>
    request<{ detail: string }>(`/organizations/${orgSlug}/roles/${roleId}`, {
      method: "DELETE",
    }),

  removeMember: (orgSlug: string, userId: number) =>
    request<{ detail: string }>(`/organizations/${orgSlug}/members/${userId}`, {
      method: "DELETE",
    }),

  getCohortMembers: (orgSlug: string, cohortId: number) =>
    request<CohortMemberResponse[]>(`/organizations/${orgSlug}/cohorts/${cohortId}/members`),

  addCohortMember: (orgSlug: string, cohortId: number, userId: number) =>
    request<CohortMemberResponse>(`/organizations/${orgSlug}/cohorts/${cohortId}/members`, {
      method: "POST",
      body: JSON.stringify({ user_id: userId }),
    }),

  removeCohortMember: (orgSlug: string, cohortId: number, userId: number) =>
    request<{ detail: string }>(`/organizations/${orgSlug}/cohorts/${cohortId}/members/${userId}`, {
      method: "DELETE",
    }),

  applyToCohort: (orgSlug: string, cohortId: number) =>
    request<{ enrollment_status: string; detail: string }>(
      `/organizations/${orgSlug}/cohorts/${cohortId}/apply`,
      { method: "POST" }
    ),

  getOrgCohortEnrollmentRequests: (orgSlug: string) =>
    request<CohortEnrollmentRequestResponse[]>(
      `/organizations/${orgSlug}/cohort-enrollment-requests`
    ),

  getCohortEnrollmentRequests: (orgSlug: string, cohortId: number) =>
    request<CohortEnrollmentRequestResponse[]>(
      `/organizations/${orgSlug}/cohorts/${cohortId}/requests`
    ),

  approveCohortEnrollmentRequest: (orgSlug: string, cohortId: number, requestId: number) =>
    request<{ detail: string }>(
      `/organizations/${orgSlug}/cohorts/${cohortId}/requests/${requestId}/approve`,
      { method: "POST" }
    ),

  rejectCohortEnrollmentRequest: (orgSlug: string, cohortId: number, requestId: number) =>
    request<{ detail: string }>(
      `/organizations/${orgSlug}/cohorts/${cohortId}/requests/${requestId}/reject`,
      { method: "POST" }
    ),

  getOrganization: (orgSlug: string) =>
    request<OrganizationResponse>(`/organizations/${orgSlug}`),

  getOrganizationMembers: (orgSlug: string) =>
    request<OrganizationMemberResponse[]>(`/organizations/${orgSlug}/members`),

  getCohorts: (orgSlug: string, includeInactive = false) =>
    request<CohortResponse[]>(
      `/organizations/${orgSlug}/cohorts${includeInactive ? "?include_inactive=true" : ""}`
    ),

  createCohort: (
    orgSlug: string,
    data: {
      name: string;
      description?: string;
      status?: string;
      starts_at: string;
      ends_at: string;
      learning_paths?: number[];
    }
  ) =>
    request<CohortResponse>(`/organizations/${orgSlug}/cohorts`, {
      method: "POST",
      body: JSON.stringify(data),
    }),

  updateCohort: (
    orgSlug: string,
    cohortId: number,
    data: {
      name?: string;
      description?: string;
      status?: string;
      starts_at?: string;
      ends_at?: string;
      learning_paths?: number[];
    }
  ) =>
    request<CohortResponse>(`/organizations/${orgSlug}/cohorts/${cohortId}`, {
      method: "PATCH",
      body: JSON.stringify(data),
    }),

  deleteCohort: (orgSlug: string, cohortId: number) =>
    request<{ detail: string }>(`/organizations/${orgSlug}/cohorts/${cohortId}`, {
      method: "DELETE",
    }),

  getLearningPaths: (orgSlug: string, includeInactive = false) =>
    request<LearningPathResponse[]>(
      `/organizations/${orgSlug}/learning-paths${includeInactive ? "?include_inactive=true" : ""}`
    ),

  getOrgCurriculum: (orgSlug: string) =>
    request<Module[]>(`/organizations/${orgSlug}/curriculum`),

  getAvailableTLDModules: (orgSlug: string) =>
    request<Module[]>(`/organizations/${orgSlug}/curriculum/available`),

  adoptTLDModule: (
    orgSlug: string,
    data: { tld_module_id: string; custom_id?: string; custom_title?: string }
  ) =>
    request<Module>(`/organizations/${orgSlug}/curriculum/adopt`, {
      method: "POST",
      body: JSON.stringify(data),
    }),

  updateOrgModuleStatus: (
    orgSlug: string,
    moduleId: string,
    data: { is_active?: boolean; is_verified?: boolean }
  ) =>
    request<Module>(`/organizations/${orgSlug}/curriculum/${moduleId}/status`, {
      method: "PATCH",
      body: JSON.stringify(data),
    }),

  removeOrgModule: (orgSlug: string, moduleId: string) =>
    request<{ detail: string }>(`/organizations/${orgSlug}/curriculum/${moduleId}`, {
      method: "DELETE",
    }),

  createLearningPath: (
    orgSlug: string,
    data: {
      name: string;
      slug: string;
      description?: string;
      visibility?: string;
      status?: string;
      modules?: string[];
    }
  ) =>
    request<LearningPathResponse>(`/organizations/${orgSlug}/learning-paths`, {
      method: "POST",
      body: JSON.stringify(data),
    }),

  updateLearningPath: (
    orgSlug: string,
    pathId: number,
    data: {
      name?: string;
      description?: string;
      visibility?: string;
      status?: string;
      modules?: string[];
    }
  ) =>
    request<LearningPathResponse>(`/organizations/${orgSlug}/learning-paths/${pathId}`, {
      method: "PATCH",
      body: JSON.stringify(data),
    }),

  deleteLearningPath: (orgSlug: string, pathId: number) =>
    request<{ detail: string }>(`/organizations/${orgSlug}/learning-paths/${pathId}`, {
      method: "DELETE",
    }),

  getInvitations: (orgSlug?: string) =>
    request<InvitationResponse[]>("/organizations/invitations", {
      headers: orgHeader(orgSlug),
    }),

  getInvitationStats: (orgSlug?: string) =>
    request<InvitationStatsResponse>("/organizations/invitations/stats", {
      headers: orgHeader(orgSlug),
    }),

  createInvitation: (data: { email: string; role?: string; cohort_id?: number | null }, orgSlug?: string) =>
    request<InvitationResponse>("/organizations/invitations", {
      method: "POST",
      headers: orgHeader(orgSlug),
      body: JSON.stringify(data),
    }),

  uploadBulkInvitations: async (file: File, cohortId?: number | null, orgSlug?: string) => {
    const token = getToken();
    const selectedOrg = orgSlug || getStoredSelectedOrg();
    const formData = new FormData();
    formData.append("file", file);
    if (cohortId) formData.append("cohort_id", cohortId.toString());

    const headers: Record<string, string> = {};
    if (token) headers["Authorization"] = `Bearer ${token}`;
    if (selectedOrg) {
      headers["X-Organization-Slug"] = selectedOrg;
      headers["X-Organization"] = selectedOrg;
    }

    const res = await fetch(`${getApiBaseUrl()}/organizations/invitations/bulk`, {
      method: "POST",
      headers,
      body: formData,
    });
    if (!res.ok) {
      const err = await res.json().catch(() => ({ detail: "Upload failed" }));
      throw new Error(err.detail || "Upload failed");
    }
    return res.json();
  },

  revokeInvitation: (id: number, orgSlug?: string) =>
    request<{ detail: string }>(`/organizations/invitations/${id}/revoke`, {
      method: "POST",
      headers: orgHeader(orgSlug),
    }),

  getAccessRequests: (orgSlug?: string) =>
    request<AccessRequestResponse[]>("/organizations/access-requests", {
      headers: orgHeader(orgSlug),
    }),

  approveAccessRequest: (id: number, orgSlug?: string) =>
    request<{ status: string; detail: string; invitation_id: number; invitation_code?: string }>(
      `/organizations/access-requests/${id}/approve`,
      {
        method: "POST",
        headers: orgHeader(orgSlug),
        body: JSON.stringify({}),
      }
    ),

  rejectAccessRequest: (id: number, reason?: string, orgSlug?: string) =>
    request<{ detail: string }>(`/organizations/access-requests/${id}/reject`, {
      method: "POST",
      headers: orgHeader(orgSlug),
      body: JSON.stringify({ reason }),
    }),

  getOrgSettings: (orgSlug: string) =>
    request<OrgSettingItemResponse[]>(`/organizations/${orgSlug}/settings`),

  getOrgSetting: (orgSlug: string, settingKey: string) =>
    request<OrgSettingItemResponse>(`/organizations/${orgSlug}/settings/${settingKey}`),

  updateOrgSetting: (orgSlug: string, key: string, value: any) =>
    request<OrgSettingItemResponse>(`/organizations/${orgSlug}/settings/${key}`, {
      method: "PATCH",
      body: JSON.stringify({ value }),
    }),

  getOrgAuditLogs: (orgSlug: string, limit: number = 50, offset: number = 0) =>
    request<AuditLogResponse[]>(`/organizations/${orgSlug}/audit-logs?limit=${limit}&offset=${offset}`),

  getOrgAnalyticsOverview: (orgSlug: string, period: string = "30d", startDate?: string, endDate?: string) => {
    let url = `/organizations/${orgSlug}/analytics/overview?period=${period}`;
    if (startDate) url += `&start_date=${encodeURIComponent(startDate)}`;
    if (endDate) url += `&end_date=${encodeURIComponent(endDate)}`;
    return request<AnalyticsOverviewResponse>(url);
  },

  getOrgAnalyticsTrends: (orgSlug: string, period: string = "30d", startDate?: string, endDate?: string) => {
    let url = `/organizations/${orgSlug}/analytics/trends?period=${period}`;
    if (startDate) url += `&start_date=${encodeURIComponent(startDate)}`;
    if (endDate) url += `&end_date=${encodeURIComponent(endDate)}`;
    return request<AnalyticsTrendsResponse>(url);
  },

  getOrgAnalyticsCohorts: (orgSlug: string) =>
    request<CohortAnalyticsItem[]>(`/organizations/${orgSlug}/analytics/cohorts`),

  getOrgAnalyticsCohortDetail: (orgSlug: string, cohortId: number) =>
    request<CohortDetailAnalyticsResponse>(`/organizations/${orgSlug}/analytics/cohorts/${cohortId}`),

  getOrgAnalyticsPaths: (orgSlug: string) =>
    request<PathAnalyticsItem[]>(`/organizations/${orgSlug}/analytics/paths`),

  getOrgAnalyticsPathDetail: (orgSlug: string, pathId: number) =>
    request<PathDetailAnalyticsResponse>(`/organizations/${orgSlug}/analytics/paths/${pathId}`),

  getOrgAnalyticsContent: (orgSlug: string) =>
    request<ContentAnalyticsResponse>(`/organizations/${orgSlug}/analytics/content`),

  getOrgAnalyticsXp: (orgSlug: string) =>
    request<XpAnalyticsResponse>(`/organizations/${orgSlug}/analytics/xp`),

  getOrgAnalyticsLearners: (orgSlug: string, cohortId?: number, search?: string) => {
    const params = new URLSearchParams();
    if (cohortId) params.set("cohort_id", String(cohortId));
    if (search) params.set("search", search);
    const qs = params.toString();
    return request<LearnerAnalyticsItem[]>(`/organizations/${orgSlug}/analytics/learners${qs ? `?${qs}` : ""}`);
  },

  getOrgAnalyticsLearnerDetail: (orgSlug: string, userId: number) =>
    request<LearnerDetailAnalyticsResponse>(`/organizations/${orgSlug}/analytics/learners/${userId}`),

  exportOrgAnalyticsBlob: (orgSlug: string, type: string) =>
    requestBlob(`/organizations/${orgSlug}/analytics/export/${type}`, {
      "X-Organization-Slug": orgSlug,
    }),
};
