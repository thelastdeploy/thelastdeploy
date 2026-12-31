// web/frontend/components/navbar.tsx

"use client";

import { useEffect, useState, useMemo } from "react";
import Link from "next/link";
import { useAuth } from "@/lib/auth";
import { api } from "@/lib/api";
import { buildOrgHandoffUrl, getStoredSelectedOrg } from "@/lib/api/client";
import { Button } from "@/components/ui/button";
import { Avatar, AvatarFallback } from "@/components/ui/avatar";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { useRouter, usePathname } from "next/navigation";
import { Sun, Moon, Hammer, Shield, Building2, GraduationCap, ChevronDown, Globe, Check, Settings, User as UserIcon, LogOut } from "lucide-react";
import type { OrganizationMembershipInfo, OrganizationPublicInfoResponse } from "@/lib/types";
import {
  canAccessPortalPage,
  canManageWorkspace as checkCanManageWorkspace,
} from "@/lib/auth/org-permissions";

export function Navbar() {
  const { user, loading, logout } = useAuth();
  const router = useRouter();
  const pathname = usePathname();
  const [theme, setTheme] = useState<"light" | "dark">("light");
  const [activeOrg, setActiveOrg] = useState<string | null>(null);
  const [orgs, setOrgs] = useState<OrganizationMembershipInfo[]>([]);
  const [publicOrgInfo, setPublicOrgInfo] = useState<OrganizationPublicInfoResponse | null>(null);

  useEffect(() => {
    const detectedSlug = getStoredSelectedOrg();
    if (!detectedSlug || detectedSlug === "tld") {
      setPublicOrgInfo(null);
      return;
    }
    api
      .getOrganizationInfo()
      .then((info) => {
        if (info && info.slug && info.slug !== "tld") {
          setPublicOrgInfo(info);
        }
      })
      .catch(() => {});
  }, []);

  useEffect(() => {
    if (typeof window !== "undefined") {
      const savedTheme = localStorage.getItem("tld:theme");
      if (savedTheme === "light") {
        document.documentElement.classList.remove("dark");
        setTheme("light");
      } else if (savedTheme === "dark") {
        document.documentElement.classList.add("dark");
        setTheme("dark");
      } else {
        const isDark = document.documentElement.classList.contains("dark");
        setTheme(isDark ? "dark" : "light");
      }
      setActiveOrg(api.getSelectedOrg());

      if (user) {
        api.getOrganizations()
          .then((data) => {
            const activeOnly = (data || []).filter((o) => o.status === "active");
            setOrgs(activeOnly);
            const currentSelected = api.getSelectedOrg();
            if (currentSelected && !activeOnly.some((o) => o.slug === currentSelected)) {
              const defaultOrg = activeOnly.find((o) => o.is_platform || o.type === "platform");
              if (defaultOrg) {
                api.setSelectedOrg(defaultOrg.slug);
                setActiveOrg(defaultOrg.slug);
              } else {
                api.clearSelectedOrg();
                setActiveOrg(null);
              }
            }
          })
          .catch(() => {});
      } else {
        setOrgs([]);
      }

      const handleWorkspaceChange = () => {
        setActiveOrg(api.getSelectedOrg());
      };
      window.addEventListener("tld:workspace-changed", handleWorkspaceChange);
      return () => window.removeEventListener("tld:workspace-changed", handleWorkspaceChange);
    }
  }, [user, pathname]);

  const toggleTheme = () => {
    const newTheme = theme === "dark" ? "light" : "dark";
    setTheme(newTheme);
    if (newTheme === "dark") {
      document.documentElement.classList.add("dark");
      localStorage.setItem("tld:theme", "dark");
    } else {
      document.documentElement.classList.remove("dark");
      localStorage.setItem("tld:theme", "light");
    }
  };

  const handleLogout = () => {
    logout();
    router.push("/");
  };

  const navLink = (href: string, label: string) => {
    const active = pathname === href || pathname.startsWith(href + "/");
    return (
      <Link
        href={href}
        className={`text-[13px] font-sans font-semibold tracking-tight px-5 h-16 min-w-[104px] inline-flex items-center justify-center transition-colors relative hover:bg-muted/50 active:bg-muted/80 ${
          active
            ? "text-[var(--accent-primary)] bg-[rgba(var(--accent-primary-rgb),0.06)]"
            : "text-muted-foreground hover:text-foreground"
        }`}
      >
        {label}
        {active && (
          <span className="absolute bottom-0 left-0 right-0 h-[2px] bg-[var(--accent-primary)]" />
        )}
      </Link>
    );
  };

  const currentOrg = orgs.find((o) => o.slug === activeOrg) || orgs.find((o) => o.type === "platform" || o.is_platform) || orgs[0];
  const isPlatform = currentOrg?.type === "platform" || currentOrg?.is_platform || currentOrg?.slug === "tld";
  const isUniversity = currentOrg?.type === "university";

  // Limit dropdown to top 3-4 workspaces, prioritizing active workspace
  const topOrgs = useMemo(() => {
    if (orgs.length <= 4) return orgs;
    const active = orgs.find((o) => o.slug === activeOrg || (!activeOrg && (o.type === "platform" || o.is_platform)));
    const others = orgs.filter((o) => o.slug !== active?.slug);
    others.sort((a, b) => (b.total_xp || 0) - (a.total_xp || 0));
    return active ? [active, ...others].slice(0, 4) : others.slice(0, 4);
  }, [orgs, activeOrg]);
  const isPlatformStaff = Boolean(
    user && user.platform_permissions && user.platform_permissions.length > 0
  );
  const canManageWorkspace = checkCanManageWorkspace(user, currentOrg);

  return (
    <nav className="border-b border-border bg-background/90 backdrop-blur-md sticky top-0 z-50">
      <div className="max-w-7xl mx-auto px-4 h-16 flex items-center justify-between">
        {/* Left: Logo + Workspace Switcher (no left border on logo, vertical dividers between/right) */}
        <div className="flex items-center h-16 border-r border-border divide-x divide-border">
          <Link
            href={user ? "/dashboard" : "/"}
            className="flex items-center gap-2.5 px-4 h-16 group hover:bg-muted/50 active:bg-muted/80 transition-colors"
          >
            <img
              src="/logo-light.png"
              alt="Logo"
              className="h-9 w-auto object-contain block dark:hidden"
            />
            <img
              src="/logo-dark.png"
              alt="Logo"
              className="h-9 w-auto object-contain hidden dark:block"
            />
            <span className="font-black text-base tracking-tight text-foreground group-hover:text-[var(--accent-primary)] transition-colors whitespace-nowrap">
              The Last Deploy
            </span>
          </Link>
          {!user && publicOrgInfo && publicOrgInfo.slug !== "tld" && (
            <div className="hidden sm:inline-flex items-center gap-2 px-4 h-16 rounded-none text-[13px] font-sans font-semibold tracking-tight">
              {publicOrgInfo.type === "university" ? (
                <GraduationCap className="h-3.5 w-3.5 text-[var(--accent-primary)] shrink-0" />
              ) : (
                <Building2 className="h-3.5 w-3.5 text-[var(--accent-primary)] shrink-0" />
              )}
              <span className="max-w-[180px] truncate text-foreground">
                {publicOrgInfo.name}
              </span>
            </div>
          )}
          {user && orgs.length > 0 && (
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <button
                  type="button"
                  className="hidden sm:inline-flex items-center gap-2 px-4 h-16 rounded-none text-[13px] font-sans font-semibold tracking-tight hover:bg-muted/50 active:bg-muted/80 transition-colors cursor-pointer outline-none"
                >
                  {isUniversity ? (
                    <GraduationCap className="h-3.5 w-3.5 text-[var(--accent-primary)] shrink-0" />
                  ) : isPlatform ? (
                    <Globe className="h-3.5 w-3.5 text-[var(--accent-primary)] shrink-0" />
                  ) : (
                    <Building2 className="h-3.5 w-3.5 text-[var(--accent-primary)] shrink-0" />
                  )}
                  <span className="max-w-[150px] truncate text-foreground">
                    {currentOrg ? (isPlatform ? "Personal" : currentOrg.name) : "Personal"}
                  </span>
                  <ChevronDown className="h-3 w-3 text-muted-foreground shrink-0" />
                </button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="start" className="w-64 p-1.5 rounded-none bg-card border-border shadow-xl">
                <div className="px-2 py-1.5 text-[10px] font-mono uppercase tracking-wider text-muted-foreground">
                  Active Workspace
                </div>
                {topOrgs.map((org) => {
                  const isSelected = activeOrg === org.slug || (!activeOrg && (org.type === "platform" || org.is_platform));
                  const isOrgUniv = org.type === "university";
                  const isOrgPlatform = org.type === "platform" || org.is_platform;

                  return (
                    <DropdownMenuItem
                      key={org.slug}
                      onClick={() => {
                        api.setSelectedOrg(org.slug);
                        setActiveOrg(org.slug);
                        const nextPath = pathname.startsWith("/org/")
                          ? isOrgPlatform
                            ? "/dashboard"
                            : `/org/${org.slug}`
                          : pathname || "/dashboard";
                        const targetUrl = buildOrgHandoffUrl(org.slug, nextPath);
                        if (typeof window !== "undefined" && !targetUrl.startsWith(window.location.origin + "/")) {
                          window.location.href = targetUrl;
                        } else if (pathname.startsWith("/org/")) {
                          router.push(nextPath);
                        } else {
                          router.refresh();
                        }
                      }}
                      className={`flex items-center justify-between p-2.5 rounded-none cursor-pointer text-xs font-medium transition-colors ${
                        isSelected ? "bg-[var(--accent-primary)]/10 text-[var(--accent-primary)] font-bold" : "hover:bg-muted"
                      }`}
                    >
                      <div className="flex items-center gap-2.5 truncate">
                        {isOrgUniv ? (
                          <GraduationCap className="h-4 w-4 shrink-0 text-[var(--accent-primary)]" />
                        ) : isOrgPlatform ? (
                          <Globe className="h-4 w-4 shrink-0 text-[var(--accent-primary)]" />
                        ) : (
                          <Building2 className="h-4 w-4 shrink-0 text-[var(--accent-primary)]" />
                        )}
                        <div className="truncate">
                          <p className="truncate text-foreground font-semibold">
                            {isOrgPlatform ? "Personal" : org.name}
                          </p>
                          <p className="text-[10px] text-muted-foreground font-mono">
                            {org.slug}
                          </p>
                        </div>
                      </div>
                      {isSelected && <Check className="h-3.5 w-3.5 shrink-0 text-[var(--accent-primary)]" />}
                    </DropdownMenuItem>
                  );
                })}
                <DropdownMenuSeparator className="my-1.5 border-border" />
                <DropdownMenuItem asChild>
                  <Link
                    href="/select-org"
                    className="flex items-center justify-between p-2 rounded-none text-xs font-mono text-muted-foreground hover:text-foreground hover:bg-muted cursor-pointer transition-colors"
                  >
                    <span className="mx-auto">Browse All Workspaces</span>
                  </Link>
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          )}
        </div>

        {/* Center: Nav links with vertical lines on both sides */}
        {(() => {
          const currentOrgObj = orgs.find((o) => o.slug === activeOrg) || null;
          const showModules = canAccessPortalPage(user, currentOrgObj, "portal.modules.view");
          const showPaths = canAccessPortalPage(user, currentOrgObj, "portal.paths.view");
          const showCohorts = canAccessPortalPage(user, currentOrgObj, "portal.cohorts.view");
          if (!showModules && !showPaths && !showCohorts) return <div className="hidden md:block" />;
          return (
            <div className="hidden md:flex items-center h-16 border-x border-border divide-x divide-border">
              {showModules && navLink("/modules", "MODULES")}
              {showPaths && navLink("/paths", "LEARNING PATHS")}
              {showCohorts && navLink("/cohorts", "COHORTS")}
            </div>
          );
        })()}

        {/* Right: Theme toggle (exact square h-16 w-16) + User menu / Auth with vertical lines on both sides */}
        <div className="flex items-center h-16 border-x border-border divide-x divide-border">
          <Button
            variant="ghost"
            size="icon"
            onClick={toggleTheme}
            className="rounded-none h-16 w-16 text-muted-foreground hover:text-foreground hover:bg-muted/50 active:bg-muted/80 shrink-0 cursor-pointer"
            aria-label="Toggle theme"
          >
            {theme === "dark" ? (
              <Sun className="h-4 w-4" />
            ) : (
              <Moon className="h-4 w-4" />
            )}
          </Button>

          {loading ? (
            <div role="status" className="flex h-16 min-w-[140px] items-center justify-center gap-2.5 px-4">
              <span className="sr-only">Loading learner profile</span>
              <div className="tld-shimmer h-6 w-6 shrink-0 motion-reduce:animate-none!" />
              <div className="hidden md:block">
                <div className="tld-shimmer h-3 w-16 motion-reduce:animate-none!" />
                <div className="tld-shimmer mt-1 h-2.5 w-10 motion-reduce:animate-none!" />
              </div>
            </div>
          ) : user ? (
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <button className="flex items-center gap-2.5 px-4 h-16 min-w-[140px] justify-center rounded-none hover:bg-muted/50 active:bg-muted/80 transition-colors text-foreground cursor-pointer outline-none">
                  <Avatar className="h-6 w-6 rounded-none shrink-0">
                    <AvatarFallback className="rounded-none text-[10px] font-mono font-bold text-white dark:text-black" style={{ backgroundColor: "var(--accent-primary)" }}>
                      {user.username.slice(0, 2).toUpperCase()}
                    </AvatarFallback>
                  </Avatar>
                  <div className="text-left hidden md:block">
                    <p className="text-xs font-black leading-none">{user.username}</p>
                    <p className="text-[10px] font-mono font-bold leading-none mt-1" style={{ color: "var(--accent-primary)" }}>
                      {user.xp} XP
                    </p>
                  </div>
                  <ChevronDown className="h-3 w-3 text-muted-foreground hidden md:block" />
                </button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="w-56 bg-card border-border rounded-none p-1.5 shadow-xl">
                {isPlatformStaff && (
                  <DropdownMenuItem onClick={() => router.push("/platform")} className="cursor-pointer text-foreground hover:bg-muted flex items-center gap-2 font-bold rounded-none py-2">
                    <Globe className="h-4 w-4 text-[var(--accent-primary)]" />
                    <span>Platform Console</span>
                  </DropdownMenuItem>
                )}
                {canManageWorkspace && currentOrg && (
                  <DropdownMenuItem
                    onClick={() => {
                      const targetUrl = buildOrgHandoffUrl(currentOrg.slug, `/org/${currentOrg.slug}`);
                      if (typeof window !== "undefined" && !targetUrl.startsWith(window.location.origin + "/")) {
                        window.location.href = targetUrl;
                      } else {
                        router.push(`/org/${currentOrg.slug}`);
                      }
                    }}
                    className="cursor-pointer text-foreground hover:bg-muted flex items-center gap-2 font-bold rounded-none py-2"
                  >
                    <Settings className="h-4 w-4 text-[var(--accent-primary)]" />
                    <span>Manage Workspace</span>
                  </DropdownMenuItem>
                )}
                {(isPlatformStaff || (canManageWorkspace && currentOrg)) && (
                  <DropdownMenuSeparator className="bg-border my-1" />
                )}
                <DropdownMenuItem onClick={() => router.push("/profile")} className="cursor-pointer text-foreground hover:bg-muted flex items-center gap-2 font-bold rounded-none py-2">
                  <UserIcon className="h-4 w-4 text-[var(--accent-primary)]" />
                  <span>Profile & Settings</span>
                </DropdownMenuItem>
                <DropdownMenuSeparator className="bg-border my-1" />
                <DropdownMenuItem onClick={handleLogout} className="cursor-pointer text-red-500 hover:bg-red-500/5 hover:text-red-400 flex items-center gap-2 font-bold rounded-none py-2">
                  <LogOut className="h-4 w-4" />
                  <span>Logout</span>
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          ) : (
            <>
              <Button variant="ghost" size="sm" asChild className="h-16 px-5 text-muted-foreground hover:text-foreground hover:bg-muted/50 active:bg-muted/80 cursor-pointer rounded-none font-sans text-[13px] font-semibold">
                <Link href="/login">Login</Link>
              </Button>
              <Button size="sm" asChild className="h-16 px-5 font-bold font-sans text-[13px] text-black rounded-none cursor-pointer hover:opacity-90 active:opacity-80 transition-opacity" style={{ backgroundColor: "var(--accent-primary)" }}>
                <Link href="/register">Sign up</Link>
              </Button>
            </>
          )}
        </div>
      </div>
    </nav>
  );
}