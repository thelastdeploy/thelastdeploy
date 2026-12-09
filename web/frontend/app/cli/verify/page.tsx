// web/frontend/app/cli/verify/page.tsx

"use client";

import { Suspense, useEffect, useState } from "react";
import { useSearchParams, useRouter } from "next/navigation";
import { Terminal, ShieldCheck, XCircle, Loader2 } from "lucide-react";
import { useAuth } from "@/lib/auth";
import { api } from "@/lib/api";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";

function CliVerifyContent() {
  const { user, loading } = useAuth();
  const searchParams = useSearchParams();
  const router = useRouter();

  const codeFromUrl = searchParams.get("code") || "";
  const [userCode, setUserCode] = useState(codeFromUrl);
  const [status, setStatus] = useState<"idle" | "authorizing" | "success" | "denied" | "error">("idle");
  const [message, setMessage] = useState<string | null>(null);

  useEffect(() => {
    if (!loading && !user) {
      const currentQuery = typeof window !== "undefined" ? window.location.search : "";
      const redirectTarget = `/login?redirect=${encodeURIComponent("/cli/verify" + currentQuery)}`;
      router.push(redirectTarget);
    }
  }, [user, loading, router]);

  useEffect(() => {
    if (codeFromUrl) {
      setUserCode(codeFromUrl);
    }
  }, [codeFromUrl]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!userCode.trim()) return;

    setStatus("authorizing");
    setMessage(null);

    try {
      const res = await api.cliAuthorize(userCode, "approve");
      setStatus("success");
      setMessage(res.detail);
    } catch (err: unknown) {
      setStatus("error");
      setMessage(err instanceof Error ? err.message : "Failed to authorize CLI");
    }
  };

  const handleDeny = async () => {
    if (!userCode.trim()) return;

    setStatus("authorizing");
    setMessage(null);

    try {
      const res = await api.cliAuthorize(userCode, "deny");
      setStatus("denied");
      setMessage(res.detail || "CLI authorization was denied.");
    } catch (err: unknown) {
      setStatus("error");
      setMessage(err instanceof Error ? err.message : "Failed to deny CLI authorization");
    }
  };

  if (loading || !user) {
    return (
      <div className="min-h-[calc(100vh-64px)] flex items-center justify-center px-4">
        <div className="flex items-center gap-3 font-mono text-xs uppercase tracking-widest text-muted-foreground">
          <Loader2 className="w-4 h-4 animate-spin text-[var(--accent-primary)]" />
          <span>Preparing CLI verification...</span>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-[calc(100vh-64px)] flex items-center justify-center px-4 py-12">
      <div className="w-full max-w-md border border-border bg-card rounded-none divide-y divide-border">
        {/* Header */}
        <div className="p-6 space-y-4">
          <div className="flex items-center justify-between">
            <div className="inline-flex items-center gap-2 px-2.5 py-1 border border-border bg-muted/40 font-mono text-[11px] uppercase tracking-widest text-muted-foreground">
              <Terminal className="w-3.5 h-3.5 text-[var(--accent-primary)]" />
              <span>Device Auth</span>
            </div>
            <span className="font-mono text-xs text-muted-foreground truncate max-w-[180px]">
              @{user.username}
            </span>
          </div>

          <div>
            <h1 className="text-2xl font-black tracking-tight text-foreground">CLI Authorization</h1>
            <p className="text-sm text-muted-foreground mt-1.5 leading-relaxed">
              Authorize your local{" "}
              <code className="px-1.5 py-0.5 border border-border bg-muted/50 font-mono text-xs text-foreground">
                tld
              </code>{" "}
              agent to sync labs and submit validated results on your behalf.
            </p>
          </div>
        </div>

        {/* Body */}
        {status === "success" ? (
          <div className="p-6 space-y-5">
            <div className="flex items-start gap-3 p-4 border border-[var(--accent-primary)]/30 bg-[var(--accent-primary)]/5">
              <ShieldCheck className="w-5 h-5 text-[var(--accent-primary)] shrink-0 mt-0.5" />
              <div className="space-y-1">
                <h2 className="text-sm font-bold text-foreground">Authorization Granted</h2>
                <p className="text-xs text-muted-foreground leading-relaxed">
                  {message || "The CLI agent is now paired with your The Last Deploy account."}
                </p>
              </div>
            </div>
            <p className="font-mono text-xs text-[var(--accent-primary)]">
              You can now close this tab and return to your terminal.
            </p>
          </div>
        ) : status === "denied" ? (
          <div className="p-6 space-y-5">
            <div className="flex items-start gap-3 p-4 border border-red-500/30 bg-red-500/5">
              <XCircle className="w-5 h-5 text-red-600 dark:text-red-400 shrink-0 mt-0.5" />
              <div className="space-y-1">
                <h2 className="text-sm font-bold text-foreground">Authorization Denied</h2>
                <p className="text-xs text-muted-foreground leading-relaxed">
                  {message || "CLI authorization was declined."}
                </p>
              </div>
            </div>
            <p className="font-mono text-xs text-muted-foreground">
              You can safely close this tab and return to your terminal.
            </p>
          </div>
        ) : (
          <form onSubmit={handleSubmit} className="divide-y divide-border">
            <div className="p-6 space-y-3">
              <Label
                htmlFor="userCode"
                className="font-mono text-[11px] font-semibold uppercase tracking-widest text-muted-foreground block"
              >
                Verification Code
              </Label>
              <Input
                id="userCode"
                type="text"
                placeholder="ABCD-EFGH"
                value={userCode}
                onChange={(e) => setUserCode(e.target.value)}
                required
                disabled={status === "authorizing"}
                className="bg-background border-border text-foreground placeholder:text-muted-foreground/45 h-14 rounded-none text-center font-mono text-2xl font-bold tracking-[0.22em] uppercase focus:border-[var(--accent-primary)] focus-visible:ring-0 w-full"
              />

              {status === "error" && message && (
                <div className="text-xs font-mono text-red-600 dark:text-red-400 bg-red-500/10 border border-red-500/25 px-3 py-2.5 rounded-none">
                  {message}
                </div>
              )}
            </div>

            <div className="grid grid-cols-2 divide-x divide-border">
              <button
                type="button"
                onClick={handleDeny}
                disabled={status === "authorizing" || !userCode.trim()}
                className="h-12 rounded-none font-mono text-xs font-semibold uppercase tracking-wider text-red-600 dark:text-red-400 hover:bg-red-500/10 transition-colors cursor-pointer disabled:opacity-40 disabled:cursor-not-allowed"
              >
                Deny
              </button>
              <button
                type="submit"
                disabled={status === "authorizing" || !userCode.trim()}
                className="h-12 rounded-none font-mono text-xs font-bold uppercase tracking-wider bg-[var(--accent-primary)] text-white dark:text-black hover:opacity-90 transition-opacity cursor-pointer disabled:opacity-40 disabled:cursor-not-allowed"
              >
                {status === "authorizing" ? "Authorizing..." : "Authorize CLI"}
              </button>
            </div>
          </form>
        )}
      </div>
    </div>
  );
}

export default function CliVerifyPage() {
  return (
    <Suspense
      fallback={
        <div className="min-h-[calc(100vh-64px)] flex items-center justify-center">
          <div className="font-mono text-xs uppercase tracking-widest text-muted-foreground animate-pulse">
            Loading verification...
          </div>
        </div>
      }
    >
      <CliVerifyContent />
    </Suspense>
  );
}
