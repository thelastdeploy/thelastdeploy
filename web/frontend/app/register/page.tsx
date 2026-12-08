// web/frontend/app/register/page.tsx

"use client";

import { useState, useEffect } from "react";
import Link from "next/link";
import { api } from "@/lib/api";
import { getStoredSelectedOrg } from "@/lib/api/client";
import type { OrganizationPublicInfoResponse } from "@/lib/types";
import { AlertCircle, Eye, EyeOff } from "lucide-react";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { GithubIcon, GoogleIcon } from "@/components/auth/brand-icons";
import { JourneyPanel } from "@/components/auth/journey-panel";
import { redirectToGithubOAuth, redirectToGoogleOAuth, isDevEnvironment } from "@/lib/auth/oauth";

const CheckCircleIcon = (props: React.SVGProps<SVGSVGElement>) => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" {...props}>
    <circle cx="12" cy="12" r="10" />
    <path d="m9 12 2 2 4-4" />
  </svg>
);

const XCircleIcon = (props: React.SVGProps<SVGSVGElement>) => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" {...props}>
    <circle cx="12" cy="12" r="10" />
    <path d="m15 9-6 6" />
    <path d="m9 9 6 6" />
  </svg>
);

export default function RegisterPage() {
  const [email, setEmail] = useState("");
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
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
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [isRegistered, setIsRegistered] = useState(false);

  const [registrationDetail, setRegistrationDetail] = useState<string | null>(null);
  const isDevEnv = isDevEnvironment();

  // Username checking states
  const [isCheckingUsername, setIsCheckingUsername] = useState(false);
  const [usernameAvailable, setUsernameAvailable] = useState<boolean | null>(null);
  const [usernameMessage, setUsernameMessage] = useState<string | null>(null);

  useEffect(() => {
    if (!username) {
      setUsernameAvailable(null);
      setUsernameMessage(null);
      setIsCheckingUsername(false);
      return;
    }

    if (username.length < 3) {
      setUsernameAvailable(false);
      setUsernameMessage("Username must be at least 3 characters");
      setIsCheckingUsername(false);
      return;
    }

    setIsCheckingUsername(true);
    setUsernameMessage(null);

    const timer = setTimeout(async () => {
      try {
        const res = await api.checkUsername(username);
        if (res.available) {
          setUsernameAvailable(true);
          setUsernameMessage("Username is available!");
        } else {
          setUsernameAvailable(false);
          setUsernameMessage(res.detail || "Username is already taken");
        }
      } catch (err) {
        setUsernameAvailable(null);
        setUsernameMessage("Could not verify username availability");
      } finally {
        setIsCheckingUsername(false);
      }
    }, 500);

    return () => clearTimeout(timer);
  }, [username]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);

    if (usernameAvailable === false) {
      setError("Please choose an available username.");
      return;
    }

    setLoading(true);
    try {
      const res = await api.register(email, username, password);
      setRegistrationDetail(res.detail);
      setIsRegistered(true);
    } catch (err: unknown) {
      setError(err instanceof Error ? err.message : "Registration failed");
    } finally {
      setLoading(false);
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

  return (
    <div className="min-h-[calc(100vh-64px)] flex flex-col lg:flex-row">
      {/* Left Column: Form */}
      <div className="flex-1 flex items-center justify-center px-6 py-12 relative">
        <div className="w-full max-w-sm">
          {isRegistered ? (
            <div className="space-y-6 text-center">
              <div className="w-14 h-14 mx-auto rounded-none bg-emerald-500/10 flex items-center justify-center border border-emerald-500/20 text-emerald-500">
                <CheckCircleIcon className="w-7 h-7" />
              </div>
              <div className="space-y-2">
                <h1 className="text-2xl font-black tracking-tight text-foreground">
                  {registrationDetail?.includes("skipped")
                    ? "Account Created!"
                    : "Check your email"}
                </h1>
                <p className="text-muted-foreground text-xs font-mono leading-relaxed">
                  {registrationDetail?.includes("skipped") ? (
                    <>
                      Account created for <span className="font-bold text-foreground">{email}</span>. Email verification is skipped. You can log in directly.
                    </>
                  ) : (
                    <>
                      We&apos;ve sent a verification link to <span className="font-bold text-foreground">{email}</span>. Please click the link in the email to activate your account.
                    </>
                  )}
                </p>
              </div>
              <Link
                href="/login"
                className="inline-flex items-center justify-center w-full h-10 rounded-none font-bold text-xs font-mono uppercase tracking-wider bg-[var(--accent-primary)] hover:opacity-90 transition-opacity text-white dark:text-black"
              >
                Go to Log in
              </Link>
            </div>
          ) : (
            <>
              <div className="mb-8 pb-5 border-b border-border/60">
                <div className="mb-4">
                  <img src="/logo-light.png" alt="Logo" className="h-12 w-auto object-contain block dark:hidden" />
                  <img src="/logo-dark.png" alt="Logo" className="h-12 w-auto object-contain hidden dark:block" />
                </div>
                <h1 className="text-2xl font-black tracking-tight text-foreground">Create account</h1>
                <p className="text-muted-foreground text-xs font-mono mt-1">
                  {orgInfo ? `Create your account to join ${orgInfo.name} workspace` : "Free forever. No credit card needed."}
                </p>
              </div>

              <form onSubmit={handleSubmit} className="space-y-4">
                <div className="space-y-1.5">
                  <Label htmlFor="username" className="text-muted-foreground text-[11px] font-mono font-semibold uppercase tracking-wider">
                    Username
                  </Label>
                  <Input
                    id="username"
                    type="text"
                    placeholder="devops_ninja"
                    value={username}
                    onChange={(e) => setUsername(e.target.value)}
                    required
                    className="h-10 rounded-none font-mono text-sm"
                  />
                  {username && (
                    <div className="text-[11px] font-mono mt-1.5 flex items-center gap-1.5 min-h-[16px]">
                      {isCheckingUsername ? (
                        <span className="text-muted-foreground animate-pulse">Checking availability...</span>
                      ) : usernameAvailable === true ? (
                        <span className="text-emerald-500 font-medium flex items-center gap-1"><CheckCircleIcon className="w-3.5 h-3.5" />{usernameMessage}</span>
                      ) : usernameAvailable === false ? (
                        <span className="text-red-500 font-medium flex items-center gap-1"><XCircleIcon className="w-3.5 h-3.5" />{usernameMessage}</span>
                      ) : null}
                    </div>
                  )}
                </div>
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
                  <Label htmlFor="password" className="text-muted-foreground text-[11px] font-mono font-semibold uppercase tracking-wider">
                    Password
                  </Label>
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
                  <div className="border border-red-500/25 border-l-2 border-l-red-500 bg-red-500/[0.06] px-4 py-3 rounded-none space-y-2">
                    <div className="flex items-center gap-2 text-[11px] font-mono font-bold uppercase tracking-wider text-red-600 dark:text-red-400">
                      <AlertCircle className="h-3.5 w-3.5 shrink-0" />
                      <span>
                        {error.toLowerCase().includes("authorized") && error.toLowerCase().includes("email")
                          ? "Domain Verification Required"
                          : "Unable to Create Account"}
                      </span>
                    </div>
                    <p className="text-xs text-foreground/90 leading-relaxed pl-5">
                      {error}
                    </p>
                    {error.toLowerCase().includes("authorized") &&
                      error.toLowerCase().includes("email") &&
                      orgInfo?.domains &&
                      orgInfo.domains.length > 0 && (
                        <div className="flex items-center flex-wrap gap-1.5 pl-5 pt-0.5">
                          {orgInfo.domains.map((d) => (
                            <span
                              key={d}
                              className="px-1.5 py-0.5 border border-red-500/30 bg-red-500/10 text-red-600 dark:text-red-400 text-[10px] font-mono font-bold"
                            >
                              @{d}
                            </span>
                          ))}
                        </div>
                      )}
                  </div>
                )}

                <button
                  type="submit"
                  disabled={loading}
                  className="w-full h-10 rounded-none font-bold text-xs font-mono uppercase tracking-wider text-white dark:text-black bg-[var(--accent-primary)] hover:opacity-90 disabled:opacity-50 disabled:cursor-not-allowed mt-2 transition-opacity cursor-pointer"
                >
                  {loading ? "Creating account..." : "Create account"}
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
                  id="github-register-btn"
                  onClick={handleGithubLogin}
                  className="w-full h-10 rounded-none border border-border bg-transparent text-foreground text-xs font-bold hover:bg-muted/40 hover:border-foreground/30 transition-colors flex items-center justify-center gap-2 cursor-pointer"
                >
                  <GithubIcon className="w-4 h-4 text-foreground" />
                  Continue with GitHub
                </button>

                <button
                  type="button"
                  id="google-register-btn"
                  onClick={handleGoogleLogin}
                  className="w-full h-10 rounded-none border border-border bg-transparent text-foreground text-xs font-bold hover:bg-muted/40 hover:border-foreground/30 transition-colors flex items-center justify-center gap-2 cursor-pointer"
                >
                  <GoogleIcon className="w-4 h-4" />
                  Continue with Google
                </button>
              </div>

              <p className="text-center text-xs font-mono text-muted-foreground mt-6">
                Already have an account?{" "}
                <Link href="/login" className="font-bold hover:underline text-[var(--accent-primary)]">
                  Log in
                </Link>
              </p>
            </>
          )}
        </div>
      </div>

      {/* Right Column */}
      <JourneyPanel />
    </div>
  );
}