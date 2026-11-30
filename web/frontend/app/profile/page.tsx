// web/frontend/app/profile/page.tsx

"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/auth";
import { LoadingSpinner } from "@/components/shared/loading-spinner";
import { Button } from "@/components/ui/button";
import { getRank, getNextRank, getXpProgress } from "@/lib/ranks";
import { ProfileOverviewTab } from "@/components/profile/profile-overview-tab";
import { ProfileSettingsTab } from "@/components/profile/profile-settings-tab";
import { ProfileSecurityTab } from "@/components/profile/profile-security-tab";
import { LayoutDashboard, Settings, ShieldCheck } from "lucide-react";

export default function ProfilePage() {
  const { user, loading, logout, refreshUser } = useAuth();
  const router = useRouter();
  const [activeTab, setActiveTab] = useState<"overview" | "settings" | "security">("overview");

  useEffect(() => {
    if (!loading && !user) router.push("/login");
  }, [user, loading, router]);

  if (loading || !user) return <LoadingSpinner className="py-40" />;

  const rank = getRank(user.xp);
  const nextRank = getNextRank(user.xp);
  const xpProgress = getXpProgress(user.xp);

  const getInitials = (name: string) => {
    const cleanName = name.startsWith("0x") ? name.slice(2) : name;
    if (!cleanName) return name.slice(0, 1).toUpperCase();
    return cleanName.slice(0, 2).toUpperCase();
  };

  return (
    <div className="max-w-7xl mx-auto px-4 py-10">
      {/* Frameless Profile Header Banner */}
      <div className="relative pb-8 flex flex-col md:flex-row items-center md:items-start gap-6">
        <div
          className="w-20 h-20 rounded-none flex items-center justify-center border-2 font-mono font-black text-2xl select-none uppercase shrink-0"
          style={{
            borderColor: rank.color,
            backgroundColor: `${rank.color}20`,
            color: rank.color,
          }}
        >
          {getInitials(user.username)}
        </div>
        <div className="flex-1 w-full text-center md:text-left space-y-3">
          <div>
            <div className="flex flex-wrap items-center justify-center md:justify-start gap-2.5">
              <h1 className="text-2xl font-black text-foreground tracking-tight">{user.username}</h1>
              <span
                className="px-2.5 py-0.5 rounded-none text-[11px] font-mono font-bold uppercase border"
                style={{
                  backgroundColor: `${rank.color}15`,
                  color: rank.color,
                  borderColor: `${rank.color}40`,
                }}
              >
                {rank.label}
              </span>
              <span className="px-2.5 py-0.5 rounded-none text-[11px] font-mono font-bold border border-border text-[var(--accent-primary)]">
                {user.xp} XP
              </span>
            </div>
            <p className="text-muted-foreground text-xs font-mono mt-1">{user.email}</p>
          </div>

          <div className="space-y-1.5 pt-1 max-w-lg mx-auto md:mx-0">
            <div className="flex justify-between text-[11px] font-mono uppercase tracking-wider text-muted-foreground">
              <span>Progress to next rank</span>
              {nextRank ? (
                <span className="font-bold" style={{ color: rank.color }}>
                  {user.xp} / {nextRank.minXp} XP
                </span>
              ) : (
                <span className="font-bold text-[var(--accent-primary)]">MAX RANK REACHED</span>
              )}
            </div>
            <div className="w-full bg-muted rounded-none h-2 overflow-hidden">
              <div
                className="h-full rounded-none transition-all duration-500"
                style={{
                  width: `${xpProgress.pct}%`,
                  backgroundColor: rank.color,
                }}
              />
            </div>
            {nextRank && (
              <div className="text-[11px] font-mono text-muted-foreground text-right">
                Next Rank: {nextRank.label} ({nextRank.minXp - user.xp} XP needed)
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Tabs Selector Navigation — Platform Console style */}
      <div className="flex items-center gap-2 flex-wrap pb-6 border-b border-border/60 select-none">
        {(
          [
            { key: "overview", label: "Overview", icon: LayoutDashboard },
            { key: "settings", label: "Account Settings", icon: Settings },
            { key: "security", label: "Security", icon: ShieldCheck },
          ] as const
        ).map((tab) => {
          const Icon = tab.icon;
          const isSelected = activeTab === tab.key;
          return (
            <Button
              key={tab.key}
              variant={isSelected ? "default" : "outline"}
              size="sm"
              onClick={() => setActiveTab(tab.key)}
              className={`rounded-none text-xs font-bold gap-1.5 cursor-pointer transition-all border ${
                isSelected
                  ? "bg-[var(--accent-primary)] text-white dark:text-black border-[var(--accent-primary)]"
                  : "text-muted-foreground hover:text-foreground border-border/60"
              }`}
            >
              <Icon className="h-3.5 w-3.5" />
              <span>{tab.label}</span>
            </Button>
          );
        })}
      </div>

      <div className="pt-2">
        {activeTab === "overview" && <ProfileOverviewTab user={user} rank={rank} />}
        {activeTab === "settings" && (
          <ProfileSettingsTab user={user} logout={logout} refreshUser={refreshUser} />
        )}
        {activeTab === "security" && <ProfileSecurityTab />}
      </div>
    </div>
  );
}
