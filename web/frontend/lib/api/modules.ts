import type { Module, ModuleDetail } from "../types";
import { request } from "./client";

export const modulesApi = {
  getModules: (filters: {
    limit?: number;
    offset?: number;
    topic?: string;
    difficulty?: string;
    search?: string;
  } = {}, signal?: AbortSignal) => {
    const query = new URLSearchParams();
    for (const [key, value] of Object.entries(filters)) {
      if (value !== undefined && value !== "") query.set(key, String(value));
    }
    return request<{ modules: Module[]; total: number }>(
      query.size ? `/modules?${query}` : "/modules", { signal }
    );
  },

  getAllModulesFull: (excludeContent?: boolean) =>
    request<ModuleDetail[]>(`/modules/all/full?exclude_content=${excludeContent ?? false}`),

  getModule: (id: string) => request<ModuleDetail>(`/modules/${id}/full`),

  verifyModule: (moduleId: string) =>
    request<{ detail?: string; status?: string }>(`/modules/${moduleId}/verify`, {
      method: "PATCH",
    }),
};
