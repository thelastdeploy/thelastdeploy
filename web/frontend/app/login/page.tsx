// web/frontend/app/login/page.tsx

"use client";

import { useEffect, useState, Suspense } from "react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { useAuth } from "@/lib/auth";
import { api } from "@/lib/api";
import { buildOrgHandoffUrl, getStoredSelectedOrg } from "@/lib/api/client";
import type { OrganizationMembershipInfo, OrganizationPublicInfoResponse } from "@/lib/types";
import { Building2, GraduationCap, Globe, ArrowRight, Check, Eye, EyeOff } from "lucide-react";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { GithubIcon, GoogleIcon } from "@/components/auth/brand-icons";
import { ShowcasePanel } from "@/components/auth/showcase-panel";
import { redirectToGithubOAuth, redirectToGoogleOAuth } from "@/lib/auth/oauth";

function LoginContent() {
  const { login } = useAuth();
  const router = useRouter();
  const searchParams = useSearchParams();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [resendLoading, setResendLoading] = useState(false);
  const [resendMessage, setResendMessage] = useState<string | null>(null);
  const [availableOrgs, setAvailableOrgs] = useState<OrganizationMembershipInfo[] | null>(null);
  const [orgInfo, setOrgInfo] = useState<OrganizationPublicInfoResponse | null>(null);

  useEffect(() => {
    const detectedSlug = getStoredSelectedOrg();
    if (!detectedSlug || detectedSlug === "tld") return;
    api
      .getOrganizationInfo()
      .then((info) => {
        if (info && info.slug && info.slug !== "tld") {
          setOrgInfo(info);
        }
      })
      .catch(() => {});
  }, []);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setResendMessage(null);
    setLoading(true);
    try {
      const { access_token, device_key } = await api.login(email, password);
      await login(access_token, device_key);

      // Check organization memberships
      let targetSlug = orgInfo?.slug || "tld";
      try {
        const orgs = await api.getOrganizations();
        if (orgInfo && orgInfo.slug !== "tld" && orgs?.some((o) => o.slug === orgInfo.slug)) {
          api.setSelectedOrg(orgInfo.slug);
          targetSlug = orgInfo.slug;
        } else if (orgs && orgs.length > 1) {
          setAvailableOrgs(orgs);
          setLoading(false);
          return;
        } else if (orgs && orgs.length === 1) {
          api.setSelectedOrg(orgs[0].slug);
          targetSlug = orgs[0].slug;
        } else {
          api.setSelectedOrg("tld");
          targetSlug = "tld";
        }
      } catch {
        api.setSelectedOrg(targetSlug);
      }

      const redirect = searchParams.get("redirect") || "/dashboard";
      const targetUrl = buildOrgHandoffUrl(targetSlug, redirect);
      if (typeof window !== "undefined" && !targetUrl.startsWith(window.location.origin + "/")) {
        window.location.href = targetUrl;
      } else {
        router.push(redirect);
      }
    } catch (err: unknown) {
      setError(err instanceof Error ? err.message : "Login failed");
    } finally {
      setLoading(false);
    }
  };

  const handleSelectOrg = (slug: string) => {
    api.setSelectedOrg(slug);
    const redirect = searchParams.get("redirect") || "/dashboard";
    const targetUrl = buildOrgHandoffUrl(slug, redirect);
    if (typeof window !== "undefined" && !targetUrl.startsWith(window.location.origin + "/")) {
      window.location.href = targetUrl;
    } else {
      router.push(redirect);
    }
  };

  const handleResendVerification = async () => {
    if (!email) return;
    setResendLoading(true);
    setResendMessage(null);
    try {
      const res = await api.resendVerification(email);
      setResendMessage(res.detail);
    } catch (err: unknown) {
      setResendMessage(err instanceof Error ? err.message : "Failed to resend verification email");
    } finally {
      setResendLoading(false);
    }
  };

  const handleGithubLogin = () => {
    const res = redirectToGithubOAuth();
    if (!res.ok && res.error) setError(res.error);
  };

  const handleGoogleLogin = () => {
    const res = redirectToGoogleOAuth();
    if (!res.ok && res.error) setError(res.error);
  };

  if (availableOrgs && availableOrgs.length > 1) {
    return (
      <div className="min-h-[calc(100vh-64px)] flex items-center justify-center px-6 py-12">
        <div className="w-full max-w-lg space-y-6">
          <div className="space-y-2 pb-4 border-b border-border/60">
            <div className="inline-flex items-center justify-center p-2.5 rounded-none bg-[var(--accent-primary)]/10 border border-[var(--accent-primary)]/20 text-[var(--accent-primary)] mb-1">
              <Building2 className="h-6 w-6" />
            </div>
            <h1 className="text-2xl font-black tracking-tight text-foreground">Select Workspace</h1>
            <p className="text-muted-foreground text-xs font-mono">
              Your account belongs to multiple organizations. Choose which workspace to enter:
            </p>
          </div>

          <div className="divide-y divide-border/50 border-y border-border/50">
            {availableOrgs.map((org) => (
              <button
                key={org.slug}
                onClick={() => handleSelectOrg(org.slug)}
                className="matrix-hover-cell w-full text-left p-4 flex items-center justify-between group cursor-pointer"
              >
                <div className="flex items-center gap-4">
                  <div className="h-10 w-10 rounded-none border border-border bg-muted/30 flex items-center justify-center font-black group-hover:border-[var(--accent-primary)]/40 group-hover:text-[var(--accent-primary)] transition-colors">
                    {org.type === "university" ? (
                      <GraduationCap className="h-5 w-5" />
                    ) : (org.type === "platform" || org.is_platform) ? (
                      <Globe className="h-5 w-5" />
                    ) : (
                      <Building2 className="h-5 w-5" />
                    )}
                  </div>
                  <div>
                    <div className="flex items-center gap-2">
                      <h3 className="font-bold text-sm text-foreground group-hover:text-[var(--accent-primary)] transition-colors">
                        {org.name}
                      </h3>
                      {(org.type === "platform" || org.is_platform) && (
                        <span className="text-[10px] uppercase font-mono px-2 py-0.5 rounded-none bg-[var(--accent-primary)]/10 border border-[var(--accent-primary)]/20 text-[var(--accent-primary)] font-bold">
                          Default
                        </span>
                      )}
                    </div>
                    <div className="flex items-center gap-2 mt-1 text-xs font-mono text-muted-foreground">
                      <span className="capitalize">{org.type}</span>
                      <span>•</span>
                      <span className="capitalize">
                        {org.roles && org.roles.length > 0 ? org.roles.join(", ") : "Learner"}
                      </span>
                      <span>•</span>
                      <span className="font-bold text-[var(--accent-primary)]">
                        {org.total_xp} XP
                      </span>
                    </div>
                  </div>
                </div>

                <div className="text-muted-foreground group-hover:text-[var(--accent-primary)] transition-colors">
                  <ArrowRight className="h-4 w-4" />
                </div>
              </button>
            ))}
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-[calc(100vh-64px)] flex flex-col lg:flex-row">
      {/* Left Column: Form */}
      <div className="flex-1 flex items-center justify-center px-6 py-12 relative">
        <div className="w-full max-w-sm">
          <div className="mb-8 pb-5 border-b border-border/60">
            <div className="mb-4 relative inline-block">
              <img src="/logo-light.png" alt="Logo" className="h-12 w-auto object-contain block dark:hidden" />
              <img src="/logo-dark.png" alt="Logo" className="h-12 w-auto object-contain hidden dark:block" />
            </div>
            <h1 className="text-2xl font-black tracking-tight text-foreground">Welcome back</h1>
            <p className="text-muted-foreground text-xs font-mono mt-1">
              {orgInfo ? `Sign in to ${orgInfo.name} workspace` : "Log in to track your progress"}
            </p>
          </div>

          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="space-y-1.5">
              <Label htmlFor="email" className="text-muted-foreground text-[11px] font-mono font-semibold uppercase tracking-wider">
                Email
              </Label>
              <Input
                id="email"
                type="email"
                placeholder="you@example.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
                className="h-10 rounded-none font-mono text-sm"
              />
            </div>
            <div className="space-y-1.5">
              <div className="flex justify-between items-center">
                <Label htmlFor="password" className="text-muted-foreground text-[11px] font-mono font-semibold uppercase tracking-wider">
                  Password
                </Label>
                <Link href="/forgot-password" className="text-[11px] font-mono font-semibold hover:underline text-[var(--accent-primary)]">
                  Forgot password?
                </Link>
              </div>
              <div className="relative">
                <Input
                  id="password"
                  type={showPassword ? "text" : "password"}
                  placeholder="••••••••"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  required
                  className="h-10 rounded-none font-mono text-sm pr-10"
                />
                <button
                  type="button"
                  onClick={() => setShowPassword((prev) => !prev)}
                  aria-label={showPassword ? "Hide password" : "Show password"}
                  className="absolute right-0 top-0 h-10 w-10 flex items-center justify-center text-muted-foreground hover:text-foreground cursor-pointer"
                >
                  {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                </button>
              </div>
            </div>

            {error && (
              <div className="text-xs font-mono text-red-500 bg-red-500/10 border border-red-500/20 px-4 py-3 rounded-none flex flex-col gap-2">
                <span>{error}</span>
                {error.includes("verify your email") && (
                  <button
                    type="button"
                    onClick={handleResendVerification}
                    disabled={resendLoading}
                    className="text-left text-xs font-bold text-[var(--accent-primary)] underline hover:opacity-80 disabled:opacity-50 cursor-pointer"
                  >
                    {resendLoading ? "Resending..." : "Resend verification email"}
                  </button>
                )}
              </div>
            )}

            {resendMessage && (
              <div className="text-xs font-mono text-emerald-500 bg-emerald-500/10 border border-emerald-500/20 px-4 py-3 rounded-none">
                {resendMessage}
              </div>
            )}

            <button
              type="submit"
              disabled={loading}
              className="w-full h-10 rounded-none font-bold text-xs font-mono uppercase tracking-wider text-white dark:text-black bg-[var(--accent-primary)] hover:opacity-90 disabled:opacity-50 disabled:cursor-not-allowed mt-2 transition-opacity cursor-pointer"
            >
              {loading ? "Logging in..." : "Log in"}
            </button>
          </form>

          <div className="relative my-6">
            <div className="absolute inset-0 flex items-center">
              <span className="w-full border-t border-border/80" />
            </div>
            <div className="relative flex justify-center text-[10px] font-mono uppercase tracking-wider">
              <span className="bg-background px-2 text-muted-foreground">Or continue with</span>
            </div>
          </div>

          <div className="flex flex-col gap-2.5">
            <button
              type="button"
              id="github-login-btn"
              onClick={handleGithubLogin}
              className="w-full h-10 rounded-none border border-border bg-transparent text-foreground text-xs font-bold hover:bg-muted/40 hover:border-foreground/30 transition-colors flex items-center justify-center gap-2 cursor-pointer"
            >
              <GithubIcon className="w-4 h-4 text-foreground" />
              Continue with GitHub
            </button>

            <button
              type="button"
              id="google-login-btn"
              onClick={handleGoogleLogin}
              className="w-full h-10 rounded-none border border-border bg-transparent text-foreground text-xs font-bold hover:bg-muted/40 hover:border-foreground/30 transition-colors flex items-center justify-center gap-2 cursor-pointer"
            >
              <GoogleIcon className="w-4 h-4" />
              Continue with Google
            </button>
          </div>

          <p className="text-center text-xs font-mono text-muted-foreground mt-6">
            Don&apos;t have an account?{" "}
            <Link href="/register" className="font-bold hover:underline text-[var(--accent-primary)]">
              Sign up
            </Link>
          </p>
        </div>
      </div>

      {/* Right Column */}
      <ShowcasePanel />
    </div>
  );
}

export default function LoginPage() {
  return (
    <Suspense
      fallback={
        <div className="min-h-[calc(100vh-64px)] flex items-center justify-center">
          <div className="text-muted-foreground animate-pulse text-sm">Loading login...</div>
        </div>
      }
    >
      <LoginContent />
    </Suspense>
  );
}