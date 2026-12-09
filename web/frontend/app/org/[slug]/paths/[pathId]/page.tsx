// web/frontend/app/org/[slug]/paths/[pathId]/page.tsx

"use client";

import { useEffect, useMemo, useState } from "react";
import { useParams, useRouter } from "next/navigation";
import { AlertCircle, BookOpen } from "lucide-react";
import { useAuth } from "@/lib/auth";
import { api } from "@/lib/api";
import { hasOrgPerm } from "@/lib/auth/org-permissions";
import { AccessRestricted } from "@/components/shared/access-restricted";
import { ConfirmModal } from "@/components/shared/confirm-modal";
import { EditorHeader } from "@/components/org/editors/editor-header";
import { PathDetailsForm } from "@/components/org/paths/path-details-form";
import { PathModulesBuilder } from "@/components/org/paths/path-modules-builder";
import type { LearningPathResponse, Module, OrganizationResponse } from "@/lib/types";

function slugifyPath(name: string): string {
  return name
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "");
}

function buildPathSnapshot(
  name: string,
  description: string,
  visibility: string,
  status: string,
  modules: string[]
): string {
  return JSON.stringify({ n: name.trim(), d: description.trim(), v: visibility, st: status, mods: modules });
}

export default function OrgLearningPathEditorPage() {
  const router = useRouter();
  const params = useParams();
  const orgSlug = (params?.slug as string) || "";
  const pathIdParam = (params?.pathId as string) || "";
  const isNew = pathIdParam === "new";
  const targetPathId = isNew ? null : parseInt(pathIdParam, 10);

  const { user, loading: authLoading } = useAuth();

  const [org, setOrg] = useState<OrganizationResponse | null>(null);
  const [learningPath, setLearningPath] = useState<LearningPathResponse | null>(null);
  const [orgModules, setOrgModules] = useState<Module[]>([]);

  const [name, setName] = useState("");
  const [slug, setSlug] = useState("");
  const [slugTouched, setSlugTouched] = useState(false);
  const [description, setDescription] = useState("");
  const [visibility, setVisibility] = useState("public");
  const [statusVal, setStatusVal] = useState("active");
  const [selectedModules, setSelectedModules] = useState<string[]>([]);
  const [initialSnapshot, setInitialSnapshot] = useState("");
  const [moduleSearch, setModuleSearch] = useState("");

  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [showDeleteConfirm, setShowDeleteConfirm] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (authLoading) return;
    if (!user) {
      router.push("/login");
      return;
    }
    if (!isNew && (targetPathId === null || isNaN(targetPathId))) {
      setError("Invalid learning path ID.");
      setLoading(false);
      return;
    }
    loadData();
  }, [authLoading, user?.id, orgSlug, pathIdParam]);

  const loadData = async () => {
    setLoading(true);
    setError(null);
    try {
      const orgData = await api.getOrganization(orgSlug);
      if (!hasOrgPerm(user, orgData, "learning_paths.view", "learning_paths.manage")) {
        setError("Access Restricted: You do not have permission to view or manage learning paths.");
        return;
      }
      if (isNew && !hasOrgPerm(user, orgData, "learning_paths.manage")) {
        setError("Access Restricted: Requires 'learning_paths.manage' permission.");
        return;
      }
      setOrg(orgData);

      const [pathsData, modsData, defaultVisSetting] = await Promise.all([
        api.getLearningPaths(orgSlug, true),
        api.getOrgCurriculum(orgSlug).catch(() => []),
        isNew
          ? api.getOrgSetting(orgSlug, "learning_paths.default_visibility").catch(() => null)
          : Promise.resolve(null),
      ]);
      setOrgModules(modsData);

      if (isNew) {
        const defaultVis =
          defaultVisSetting?.value === "private" || defaultVisSetting?.value === "public"
            ? defaultVisSetting.value
            : "public";
        setLearningPath(null);
        setName("");
        setSlug("");
        setSlugTouched(false);
        setDescription("");
        setVisibility(defaultVis);
        setStatusVal("active");
        setSelectedModules([]);
        setInitialSnapshot(buildPathSnapshot("", "", defaultVis, "active", []));
      } else {
        const found = pathsData.find((p) => p.id === targetPathId);
        if (!found) {
          setError("Learning path not found in this organization.");
          return;
        }
        setLearningPath(found);
        setName(found.name);
        setSlug(found.slug);
        setDescription(found.description || "");
        setVisibility(found.visibility);
        setStatusVal(found.status);
        setSelectedModules(found.modules || []);
        setInitialSnapshot(
          buildPathSnapshot(
            found.name,
            found.description || "",
            found.visibility,
            found.status,
            found.modules || []
          )
        );
      }
    } catch (err: any) {
      setError(err.message || "Failed to load learning path.");
    } finally {
      setLoading(false);
    }
  };

  const canManage = hasOrgPerm(user, org, "learning_paths.manage");

  const hasChanges = useMemo(
    () => buildPathSnapshot(name, description, visibility, statusVal, selectedModules) !== initialSnapshot,
    [name, description, visibility, statusVal, selectedModules, initialSnapshot]
  );

  const moduleMap = useMemo(() => {
    const map: Record<string, Module> = {};
    orgModules.forEach((m) => {
      map[m.id] = m;
    });
    return map;
  }, [orgModules]);

  const availableModules = useMemo(() => {
    const selectedSet = new Set(selectedModules);
    const q = moduleSearch.trim().toLowerCase();
    return orgModules.filter((m) => {
      if (selectedSet.has(m.id)) return false;
      if (m.is_active === false || m.status === "draft" || m.status?.endsWith("_inactive")) {
        return false;
      }
      if (!q) return true;
      return m.title.toLowerCase().includes(q) || m.id.toLowerCase().includes(q);
    });
  }, [orgModules, selectedModules, moduleSearch]);

  const addModule = (modId: string) => {
    if (!canManage) return;
    setSelectedModules((prev) => (prev.includes(modId) ? prev : [...prev, modId]));
  };

  const removeModule = (modId: string) => {
    if (!canManage) return;
    setSelectedModules((prev) => prev.filter((id) => id !== modId));
  };

  const moveModule = (idx: number, delta: -1 | 1) => {
    if (!canManage) return;
    const target = idx + delta;
    if (target < 0 || target >= selectedModules.length) return;
    setSelectedModules((prev) => {
      const next = [...prev];
      const [item] = next.splice(idx, 1);
      next.splice(target, 0, item);
      return next;
    });
  };

  const handleReset = () => {
    if (!learningPath) return;
    setName(learningPath.name);
    setDescription(learningPath.description || "");
    setVisibility(learningPath.visibility);
    setStatusVal(learningPath.status);
    setSelectedModules(learningPath.modules || []);
    setError(null);
  };

  const handleSave = async () => {
    if (!name.trim()) {
      setError("Learning path name is required.");
      return;
    }
    if (selectedModules.length === 0) {
      setError("Add at least one module to this learning path.");
      return;
    }
    const finalSlug = (slug || slugifyPath(name)).trim();
    if (isNew && !finalSlug) {
      setError("Learning path slug is required.");
      return;
    }
    setSaving(true);
    setError(null);
    try {
      if (isNew) {
        const created = await api.createLearningPath(orgSlug, {
          name: name.trim(),
          slug: finalSlug,
          description: description.trim() || undefined,
          visibility,
          status: statusVal,
          modules: selectedModules,
        });
        router.replace(`/org/${orgSlug}/paths/${created.id}`);
      } else if (learningPath) {
        const updated = await api.updateLearningPath(orgSlug, learningPath.id, {
          name: name.trim(),
          description: description.trim() || undefined,
          visibility,
          status: statusVal,
          modules: selectedModules,
        });
        setLearningPath(updated);
        setInitialSnapshot(
          buildPathSnapshot(
            updated.name,
            updated.description || "",
            updated.visibility,
            updated.status,
            updated.modules || []
          )
        );
      }
    } catch (err: any) {
      setError(err.message || "Failed to save learning path.");
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async () => {
    if (!learningPath) return;
    setShowDeleteConfirm(false);
    setSaving(true);
    setError(null);
    try {
      await api.deleteLearningPath(orgSlug, learningPath.id);
      router.push(`/org/${orgSlug}?tab=paths`);
    } catch (err: any) {
      setError(err.message || "Failed to delete learning path.");
      setSaving(false);
    }
  };

  if (authLoading || loading) {
    return (
      <div className="min-h-[calc(100vh-64px)] flex items-center justify-center">
        <span className="text-muted-foreground text-sm font-mono">Loading learning path...</span>
      </div>
    );
  }

  if (error && !org) {
    return (
      <AccessRestricted
        title="Access Denied"
        message={error}
        backHref={`/org/${orgSlug}?tab=paths`}
        backLabel="Return to Learning Paths"
        icon={<AlertCircle className="h-7 w-7 text-destructive" />}
      />
    );
  }

  return (
    <div className="min-h-[calc(100vh-64px)] bg-background text-foreground pb-12">
      <EditorHeader
        icon={<BookOpen className="h-4 w-4" />}
        title={isNew ? "Create Learning Path" : learningPath?.name || "Learning Path"}
        subtitle={`${org?.name || ""} • ${selectedModules.length} ordered modules`}
        statusBadge={statusVal}
        isNew={isNew}
        canManage={canManage}
        hasChanges={hasChanges}
        saving={saving}
        saveDisabled={!name.trim() || selectedModules.length === 0}
        createLabel="Create Path"
        deleteLabel="Delete"
        onBack={() => router.push(`/org/${orgSlug}?tab=paths`)}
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

        <PathDetailsForm
          name={name}
          slug={slug}
          description={description}
          visibility={visibility}
          statusVal={statusVal}
          isNew={isNew}
          canManage={canManage}
          onNameChange={(val) => {
            setName(val);
            if (isNew && !slugTouched) setSlug(slugifyPath(val));
          }}
          onSlugChange={(val) => {
            setSlugTouched(true);
            setSlug(val);
          }}
          onDescriptionChange={setDescription}
          onVisibilityChange={setVisibility}
          onStatusChange={setStatusVal}
        />

        <PathModulesBuilder
          orgName={org?.name}
          selectedModules={selectedModules}
          moduleMap={moduleMap}
          availableModules={availableModules}
          moduleSearch={moduleSearch}
          canManage={canManage}
          onModuleSearchChange={setModuleSearch}
          onAddModule={addModule}
          onRemoveModule={removeModule}
          onMoveModule={moveModule}
        />
      </div>

      {!isNew && learningPath && (
        <ConfirmModal
          isOpen={showDeleteConfirm}
          title="Delete Learning Path"
          message={`Are you sure you want to permanently delete "${learningPath.name}"? This action cannot be undone.`}
          confirmText="Delete Learning Path"
          type="danger"
          onConfirm={handleDelete}
          onCancel={() => setShowDeleteConfirm(false)}
        />
      )}
    </div>
  );
}
