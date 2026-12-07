// web/frontend/app/paths/page.tsx

"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/auth";
import { api } from "@/lib/api";
import { useWorkspaceSync } from "@/lib/hooks/use-workspace-sync";
import { usePortalAccess } from "@/lib/hooks/use-portal-access";
import { LearningPathResponse, Module } from "@/lib/types";
import { LoadingSpinner } from "@/components/shared/loading-spinner";
import { AccessRestricted } from "@/components/shared/access-restricted";
import { EmptyState } from "@/components/shared/empty-state";
import { 
  BookOpen, Layers, ArrowRight, ExternalLink, ShieldAlert
} from "lucide-react";
import Link from "next/link";
import { Button } from "@/components/ui/button";

export default function LearningPathsPage() {
  const { user, loading: authLoading } = useAuth();
  const router = useRouter();
  const [paths, setPaths] = useState<LearningPathResponse[]>([]);
  const [modules, setModules] = useState<Module[]>([]);
  const [loading, setLoading] = useState(true);
  const selectedOrg = useWorkspaceSync() || "tld";
  const { allowed, checking } = usePortalAccess("portal.paths.view", selectedOrg);
  const [activeOrg, setActiveOrg] = useState<string>("tld");
  const [orgName, setOrgName] = useState<string>("Personal");

  useEffect(() => {
    setActiveOrg(selectedOrg);
    setLoading(true);

    Promise.all([
      api.getLearningPaths(selectedOrg).catch(() => []),
      api.getModules().catch(() => ({ modules: [] })),
      api.getOrganizations().catch(() => []),
    ])
      .then(([pathsData, modulesData, orgsData]) => {
        setPaths(pathsData || []);
        const rawList = Array.isArray(modulesData) ? modulesData : (modulesData as any)?.modules || [];
        setModules(rawList);
        const current = orgsData.find((o) => o.slug === selectedOrg);
        if (current) {
          setOrgName(current.type === "platform" || current.is_platform ? "Personal" : current.name);
        }
      })
      .catch((err) => console.error("Error loading learning paths:", err))
      .finally(() => setLoading(false));
  }, [user, selectedOrg]);

  if (authLoading || checking || loading) {
    return (
      <div className="min-h-[calc(100vh-64px)] flex items-center justify-center">
        <LoadingSpinner />
      </div>
    );
  }

  if (!allowed) {
    return (
      <AccessRestricted
        title="Learning Paths Access Restricted"
        message="Your role in this organization does not include permission to access Learning Paths."
        backHref="/dashboard"
        backLabel="Return to Dashboard"
        icon={<ShieldAlert className="h-7 w-7 text-destructive" />}
      />
    );
  }

  return (
    <div className="min-h-[calc(100vh-64px)]">
      {/* Header Banner */}
      <div className="border-b border-border bg-card/30">
        <div className="max-w-7xl mx-auto px-4 py-12">
          <div className="flex items-start justify-between gap-6 flex-wrap">
            <div>
              <h1 className="text-4xl font-black tracking-tight text-foreground">
                Learning Paths
              </h1>
              <p className="mt-2 text-muted-foreground max-w-xl text-sm leading-relaxed">
                Step-by-step structured curricula guiding you from fundamental DevOps tools to production-grade infrastructure scenarios.
              </p>
            </div>
          </div>
        </div>
      </div>

      {/* Content Area - Open Matrix Grid */}
      <div className="max-w-7xl mx-auto px-4 py-8">
        {paths.length === 0 ? (
          <EmptyState
            icon={<BookOpen className="h-8 w-8" />}
            title="No Learning Paths in this Workspace"
            description={`There are no curated tracks published in ${orgName} yet. Check back soon or switch workspaces.`}
            className="py-20 bg-card/20"
            action={
              <Button variant="outline" size="sm" asChild className="rounded-none text-xs font-bold">
                <Link href="/modules">Browse All Modules →</Link>
              </Button>
            }
          />
        ) : (
          <div className="relative overflow-visible">
            {/* Continuous Vertical Divider Line down the center */}
            <div className="matrix-line-v left-1/2 hidden lg:block" />

            <div className="flex flex-col relative">
              {Array.from({ length: Math.ceil(paths.length / 2) }, (_, rIdx) => {
                const row = paths.slice(rIdx * 2, rIdx * 2 + 2);
                const isLastRow = rIdx === Math.ceil(paths.length / 2) - 1;

                return (
                  <div key={rIdx} className="relative">
                    <div className="grid grid-cols-1 lg:grid-cols-2">
                      {row.map((path, cIdx) => {
                        const globalIndex = rIdx * 2 + cIdx;
                        const isLastInColMobile = isLastRow && cIdx === row.length - 1;

                        const themePalette = [
                          { border: "#10b981", bgDark: "rgba(16, 185, 129, 0.12)", bgLight: "rgba(16, 185, 129, 0.06)", text: "#10b981", label: "DevOps" },
                          { border: "#06b6d4", bgDark: "rgba(6, 182, 212, 0.12)", bgLight: "rgba(6, 182, 212, 0.06)", text: "#06b6d4", label: "Cloud" },
                          { border: "#a855f7", bgDark: "rgba(168, 85, 247, 0.12)", bgLight: "rgba(168, 85, 247, 0.06)", text: "#a855f7", label: "Containers" },
                          { border: "#f59e0b", bgDark: "rgba(245, 158, 11, 0.12)", bgLight: "rgba(245, 158, 11, 0.06)", text: "#f59e0b", label: "Systems" },
                          { border: "#3b82f6", bgDark: "rgba(59, 130, 246, 0.12)", bgLight: "rgba(59, 130, 246, 0.06)", text: "#3b82f6", label: "Architecture" },
                        ];
                        const theme = themePalette[globalIndex % themePalette.length];

                        return (
                          <div
                            key={path.id}
                            className={`group relative p-2.5 sm:p-3 text-left transition-colors border-0 ${
                              !isLastInColMobile ? "max-lg:border-b max-lg:border-border/40" : ""
                            }`}
                          >
                            {/* Sharp-Cornered Inset Tile (100% invisible when idle, inset highlight when hovered) */}
                            <Link
                              href={`/paths/${path.id}?org=${encodeURIComponent(activeOrg)}`}
                              className="matrix-hover-cell w-full h-full min-h-[210px] p-6 sm:p-7 rounded-none flex flex-col justify-between cursor-pointer"
                            >
                              <div className="space-y-4">
                                <div className="flex items-start justify-between gap-4">
                                  <div className="flex items-center gap-3">
                                    <div
                                      className="h-10 w-10 rounded-none flex items-center justify-center font-black shrink-0 transition-colors"
                                      style={{
                                        backgroundColor: `${theme.border}20`,
                                        color: theme.text,
                                      }}
                                    >
                                      <Layers className="h-5 w-5" />
                                    </div>
                                    <div>
                                      <h3 className="font-bold text-lg text-foreground group-hover:text-foreground transition-colors">
                                        {path.name}
                                      </h3>
                                    </div>
                                  </div>
                                  <span
                                    className="text-[10px] font-mono uppercase px-2 py-0.5 rounded-none font-bold shrink-0"
                                    style={{
                                      backgroundColor: `${theme.border}15`,
                                      color: theme.text,
                                    }}
                                  >
                                    {path.modules?.length || 0} {(path.modules?.length || 0) === 1 ? "module" : "modules"}
                                  </span>
                                </div>

                                <p className="text-xs text-muted-foreground leading-relaxed line-clamp-2">
                                  {path.description || "A complete sequential mastery journey through essential DevOps architecture and automation practices."}
                                </p>
                              </div>

                              <div className="pt-4 mt-4 border-t border-border/40 flex items-center justify-between text-[11px] font-mono text-muted-foreground">
                                <span className="inline-flex items-center gap-1.5">
                                  <BookOpen className="h-3.5 w-3.5" />
                                  <span className="capitalize">{path.visibility} track</span>
                                </span>
                                <ArrowRight className="h-3.5 w-3.5 text-muted-foreground group-hover:text-[var(--accent-primary)] transition-colors" />
                              </div>
                            </Link>
                          </div>
                        );
                      })}
                    </div>

                    {/* Continuous Horizontal Row Divider Line (omitted on last row) */}
                    {!isLastRow && (
                      <div className="matrix-line-h bottom-0 hidden lg:block" />
                    )}
                  </div>
                );
              })}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
