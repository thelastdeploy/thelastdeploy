// web/frontend/hooks/use-modules.ts
//
// Memory-cached modules list.
// - Scoped to the currently active organization workspace
// - Same tab navigation (client-side routing) → served from memory for current org
// - Workspace switch / manual reload → fetches fresh modules for that workspace

import { useEffect, useRef, useState } from "react";
import { api } from "@/lib/api";
import { Module, ModuleDetail } from "@/lib/types";

// In-memory cache surviving client-side navigation, keyed by organization slug
let memoryModulesCache: { org: string | null; modules: Module[] } | null = null;

export function clearModulesMemoryCache(): void {
  memoryModulesCache = null;
}

export function patchModulesMemoryCache(moduleId: string, completedSectionsOrSectionId: number | string): void {
  if (!memoryModulesCache) return;
  memoryModulesCache.modules = memoryModulesCache.modules.map((m) => {
    if (m.id === moduleId) {
      if (typeof completedSectionsOrSectionId === "number") {
        return { ...m, completed_sections: completedSectionsOrSectionId };
      } else {
        const newCompleted = Math.min(m.completed_sections + 1, m.total_sections);
        return { ...m, completed_sections: newCompleted };
      }
    }
    return m;
  });
}

export function updateModuleInMemoryCache(updated: ModuleDetail | Module): void {
  if (!memoryModulesCache) return;
  memoryModulesCache.modules = memoryModulesCache.modules.map((m) => {
    if (m.id === updated.id) {
      const completedSections = "sections" in updated
        ? updated.sections.filter((s) => s.section_completed).length
        : updated.completed_sections;

      return {
        ...m,
        title: updated.title,
        description: updated.description,
        topic: updated.topic,
        difficulty: updated.difficulty,
        estimated_minutes: updated.estimated_minutes,
        total_xp: updated.total_xp,
        total_sections: updated.total_sections,
        completed_sections: completedSections,
      };
    }
    return m;
  });
}

export function useModules() {
  const [activeOrg, setActiveOrg] = useState<string | null>(typeof window !== "undefined" ? api.getSelectedOrg() : null);
  const isCacheValid = memoryModulesCache && memoryModulesCache.org === activeOrg;
  const [modules, setModules] = useState<Module[]>(isCacheValid ? memoryModulesCache!.modules : []);
  const [loading, setLoading] = useState(!isCacheValid);
  const [error, setError] = useState<string | null>(null);

  const fetchModules = (orgSlug: string | null) => {
    if (memoryModulesCache && memoryModulesCache.org === orgSlug) {
      setModules(memoryModulesCache.modules);
      setLoading(false);
      return;
    }

    setLoading(true);
    setError(null);
    api.getModules()
      .then(({ modules }) => {
        memoryModulesCache = { org: orgSlug, modules };
        setModules(modules);
      })
      .catch((e) => setError(e.message))
      .finally(() => setLoading(false));
  };

  useEffect(() => {
    const current = api.getSelectedOrg();
    setActiveOrg(current);
    fetchModules(current);

    const handleWorkspaceChange = () => {
      const updated = api.getSelectedOrg();
      setActiveOrg(updated);
      clearModulesMemoryCache();
      fetchModules(updated);
    };

    window.addEventListener("tld:workspace-changed", handleWorkspaceChange);
    return () => window.removeEventListener("tld:workspace-changed", handleWorkspaceChange);
  }, []);

  return { modules, loading, error };
}

// Keep partial pages separate from the complete catalogue used by other views.
export function useModulePages(topic: string, difficulty: string, search: string) {
  const [columns, setColumns] = useState(1);
  const [modules, setModules] = useState<Module[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(false);
  const next = useRef(() => {});

  useEffect(() => {
    const medium = window.matchMedia("(min-width: 48rem)");
    const large = window.matchMedia("(min-width: 64rem)");
    let controller: AbortController | undefined;
    let loaded = 0;
    let available = Infinity;
    let target = 0;

    async function fetchPage() {
      if (controller || loaded >= Math.min(target, available)) return;
      const request = new AbortController();
      controller = request;
      setLoading(true);
      setError(false);
      try {
        const page = await api.getModules({
          topic: topic === "all" ? undefined : topic,
          difficulty: difficulty === "all" ? undefined : difficulty,
          search, offset: loaded, limit: target - loaded,
        }, request.signal);
        if (request.signal.aborted) return;
        available = page.total;
        loaded += page.modules.length;
        setModules((previous) => [...previous, ...page.modules]);
        setTotal(available);
        controller = undefined;
        if (page.modules.length && loaded < Math.min(target, available)) {
          // The viewport widened while the previous request was pending.
          void fetchPage();
          return;
        }
      } catch {
        if (request.signal.aborted) return;
        controller = undefined;
        setError(true);
      }
      setLoading(false);
    }

    function resize() {
      const count = large.matches ? 3 : medium.matches ? 2 : 1;
      setColumns(count);
      target = Math.max(target, 4 * count);
      next.current = () => {
        if (!controller && loaded >= target) target += 2 * count;
        void fetchPage();
      };
      void fetchPage();
    }
    function reset() {
      controller?.abort();
      controller = undefined;
      loaded = target = 0;
      available = Infinity;
      setModules([]);
      setTotal(0);
      resize();
    }
    reset();
    window.addEventListener("tld:workspace-changed", reset);
    medium.addEventListener("change", resize);
    large.addEventListener("change", resize);
    return () => {
      controller?.abort();
      window.removeEventListener("tld:workspace-changed", reset);
      medium.removeEventListener("change", resize);
      large.removeEventListener("change", resize);
    };
  }, [topic, difficulty, search]);

  return { modules, total, columns, loading, error, loadMore: () => next.current() };
}
