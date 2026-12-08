// web/frontend/app/join/setup/page.tsx

"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { api } from "@/lib/api";
import { setToken } from "@/lib/api/client";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { UserCheck, AlertCircle, ArrowRight, ShieldCheck, Eye, EyeOff } from "lucide-react";

export default function JoinSetupPage() {
  const router = useRouter();
  const [onboardingToken, setOnboardingToken] = useState<string | null>(null);
  const [email, setEmail] = useState<string>("");
  const [orgName, setOrgName] = useState<string>("");

  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (typeof window !== "undefined") {
      const token = sessionStorage.getItem("tld:onboarding_token");
      const savedEmail = sessionStorage.getItem("tld:onboarding_email") || "";
      const savedOrg = sessionStorage.getItem("tld:onboarding_org") || "";

      if (!token) {
        router.push("/join");
        return;
      }

      setOnboardingToken(token);
      setEmail(savedEmail);
      setOrgName(savedOrg);

      if (savedEmail && !username) {
        const prefix = savedEmail.split("@")[0].replace(/[^a-zA-Z0-9_-]/g, "");
        setUsername(prefix);
      }
    }
  }, [router]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!onboardingToken) return;

    if (!username.trim() || username.length < 3) {
      setError("Username must be at least 3 characters.");
      return;
    }

    if (password.length < 8) {
      setError("Password must be at least 8 characters.");
      return;
    }

    if (password !== confirmPassword) {
      setError("Passwords do not match.");
      return;
    }

    setLoading(true);
    setError(null);

    try {
      const res = await api.completeOnboardingSetup(onboardingToken, username.trim(), password);
      sessionStorage.removeItem("tld:onboarding_token");
      sessionStorage.removeItem("tld:onboarding_email");
      sessionStorage.removeItem("tld:onboarding_org");

      setToken(res.access_token);
      window.location.href = "/dashboard";
    } catch (err: any) {
      setError(err.message || "Failed to complete setup. The invitation session may have expired.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-[calc(100vh-64px)] flex items-center justify-center px-4 py-12">
      <div className="w-full max-w-md space-y-6">
        <div className="text-center space-y-2">
          <div className="inline-flex items-center justify-center p-2.5 border border-[var(--accent-primary)]/30 bg-[var(--accent-primary)]/10 text-[var(--accent-primary)] mb-1">
            <UserCheck className="h-5 w-5" />
          </div>
          <h1 className="text-2xl sm:text-3xl font-black tracking-tight text-foreground">
            Welcome to {orgName || "TLD"}
          </h1>
          <p className="text-muted-foreground text-xs sm:text-sm max-w-sm mx-auto">
            Set your username and password to finalize your workspace account.
          </p>
        </div>

        <div className="border border-border bg-background/80 rounded-none">
          <form onSubmit={handleSubmit}>
            <div className="p-6 pb-4 border-b border-border">
              <h2 className="text-xs font-mono uppercase tracking-wider font-bold text-foreground">
                Account Setup
              </h2>
              <p className="text-xs text-muted-foreground font-mono mt-1">
                {email ? `Account email: ${email}` : "Create your credentials"}
              </p>
            </div>

            <div className="p-6 space-y-4">
              {error && (
                <div className="border border-red-500/25 border-l-2 border-l-red-500 bg-red-500/[0.06] px-4 py-3 rounded-none text-xs font-mono text-red-600 dark:text-red-400 flex items-start gap-2">
                  <AlertCircle className="h-4 w-4 shrink-0 mt-0.5" />
                  <span>{error}</span>
                </div>
              )}

              <div className="space-y-1.5">
                <Label className="text-muted-foreground text-[11px] font-mono font-semibold uppercase tracking-wider">
                  Choose Username
                </Label>
                <Input
                  type="text"
                  placeholder="e.g. alex_dev"
                  value={username}
                  onChange={(e) => setUsername(e.target.value)}
                  required
                  minLength={3}
                  className="h-10 rounded-none font-mono text-sm"
                />
              </div>

              <div className="space-y-1.5">
                <Label className="text-muted-foreground text-[11px] font-mono font-semibold uppercase tracking-wider">
                  Set Password
                </Label>
                <div className="relative">
                  <Input
                    type={showPassword ? "text" : "password"}
                    placeholder="At least 8 characters"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    required
                    minLength={8}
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

              <div className="space-y-1.5">
                <Label className="text-muted-foreground text-[11px] font-mono font-semibold uppercase tracking-wider">
                  Confirm Password
                </Label>
                <div className="relative">
                  <Input
                    type={showConfirmPassword ? "text" : "password"}
                    placeholder="Re-enter password"
                    value={confirmPassword}
                    onChange={(e) => setConfirmPassword(e.target.value)}
                    required
                    minLength={8}
                    className="h-10 rounded-none font-mono text-sm pr-10"
                  />
                  <button
                    type="button"
                    onClick={() => setShowConfirmPassword((prev) => !prev)}
                    aria-label={showConfirmPassword ? "Hide password" : "Show password"}
                    className="absolute right-0 top-0 h-10 w-10 flex items-center justify-center text-muted-foreground hover:text-foreground cursor-pointer"
                  >
                    {showConfirmPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                  </button>
                </div>
              </div>

              <div className="border-l-2 border-[var(--accent-primary)] bg-muted/30 px-3 py-2.5 text-[11px] font-mono text-muted-foreground flex items-center gap-2">
                <ShieldCheck className="h-3.5 w-3.5 text-[var(--accent-primary)] shrink-0" />
                <span>
                  Your account will be scoped exclusively to <strong className="text-foreground">{orgName || "this organization"}</strong>.
                </span>
              </div>

              <Button
                type="submit"
                disabled={loading}
                className="w-full rounded-none bg-[var(--accent-primary)] text-white dark:text-black hover:opacity-90 font-bold text-xs font-mono uppercase tracking-wider h-10 cursor-pointer flex items-center justify-center gap-2"
              >
                {loading ? (
                  "Setting up your account..."
                ) : (
                  <>
                    <span>Complete Setup &amp; Enter Dashboard</span>
                    <ArrowRight className="h-4 w-4" />
                  </>
                )}
              </Button>
            </div>
          </form>
        </div>
      </div>
    </div>
  );
}
