// web/frontend/app/reset-password/page.tsx

"use client";

import { Suspense, useState } from "react";
import { useSearchParams } from "next/navigation";
import Link from "next/link";
import { AlertCircle, AlertTriangle, Eye, EyeOff, ShieldCheck } from "lucide-react";
import { api } from "@/lib/api";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";

function ResetPasswordContent() {
  const searchParams = useSearchParams();
  const token = searchParams.get("token");

  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);

    if (!token) {
      setError("Reset token is missing. Please request a new password reset.");
      return;
    }

    if (password !== confirmPassword) {
      setError("Passwords do not match.");
      return;
    }

    if (password.length < 8) {
      setError("Password must be at least 8 characters long.");
      return;
    }

    setLoading(true);
    try {
      await api.resetPassword(token, password);
      setSuccess(true);
    } catch (err: unknown) {
      setError(err instanceof Error ? err.message : "Failed to reset password.");
    } finally {
      setLoading(false);
    }
  };

  if (!token) {
    return (
      <div className="min-h-[calc(100vh-64px)] flex items-center justify-center px-4 py-12">
        <div className="w-full max-w-md border border-border bg-background/80 p-8 rounded-none text-center space-y-5">
          <div className="w-12 h-12 mx-auto rounded-none bg-red-500/10 flex items-center justify-center border border-red-500/25 text-red-500">
            <AlertTriangle className="w-5 h-5" />
          </div>
          <div className="space-y-1.5">
            <h1 className="text-2xl font-black tracking-tight text-foreground">Invalid Reset Request</h1>
            <p className="text-muted-foreground text-xs font-mono leading-relaxed">
              The reset token is missing or invalid. Please check your link or request a new password reset.
            </p>
          </div>
          <Link
            href="/forgot-password"
            className="inline-flex items-center justify-center w-full h-10 rounded-none font-bold text-xs font-mono uppercase tracking-wider bg-[var(--accent-primary)] hover:opacity-90 transition-opacity text-white dark:text-black"
          >
            Request New Reset Link
          </Link>
        </div>
      </div>
    );
  }

  if (success) {
    return (
      <div className="min-h-[calc(100vh-64px)] flex items-center justify-center px-4 py-12">
        <div className="w-full max-w-md border border-border bg-background/80 p-8 rounded-none text-center space-y-5">
          <div className="w-12 h-12 mx-auto rounded-none bg-emerald-500/10 flex items-center justify-center border border-emerald-500/25 text-emerald-500">
            <ShieldCheck className="w-5 h-5" />
          </div>
          <div className="space-y-1.5">
            <h1 className="text-2xl font-black tracking-tight text-foreground">Password Reset</h1>
            <p className="text-muted-foreground text-xs font-mono leading-relaxed">
              Your password has been successfully updated.
            </p>
          </div>
          <Link
            href="/login"
            className="inline-flex items-center justify-center w-full h-10 rounded-none font-bold text-xs font-mono uppercase tracking-wider bg-[var(--accent-primary)] hover:opacity-90 transition-opacity text-white dark:text-black"
          >
            Log in Now
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-[calc(100vh-64px)] flex items-center justify-center px-4 py-12">
      <div className="w-full max-w-sm">
        <div className="mb-8 pb-5 border-b border-border/60">
          <div className="mb-4 relative inline-block">
            <img src="/logo-light.png" alt="Logo" className="h-12 w-auto object-contain block dark:hidden" />
            <img src="/logo-dark.png" alt="Logo" className="h-12 w-auto object-contain hidden dark:block" />
          </div>
          <h1 className="text-2xl font-black tracking-tight text-foreground">Reset password</h1>
          <p className="text-muted-foreground text-xs font-mono mt-1">
            Choose a strong new password for your account
          </p>
        </div>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="space-y-1.5">
            <Label htmlFor="password" className="text-muted-foreground text-[11px] font-mono font-semibold uppercase tracking-wider">
              New Password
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

          <div className="space-y-1.5">
            <Label htmlFor="confirmPassword" className="text-muted-foreground text-[11px] font-mono font-semibold uppercase tracking-wider">
              Confirm New Password
            </Label>
            <div className="relative">
              <Input
                id="confirmPassword"
                type={showConfirmPassword ? "text" : "password"}
                placeholder="••••••••"
                value={confirmPassword}
                onChange={(e) => setConfirmPassword(e.target.value)}
                required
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

          {error && (
            <div className="border border-red-500/25 border-l-2 border-l-red-500 bg-red-500/[0.06] px-4 py-3 rounded-none text-xs font-mono text-red-600 dark:text-red-400 flex items-start gap-2">
              <AlertCircle className="h-4 w-4 shrink-0 mt-0.5" />
              <span>{error}</span>
            </div>
          )}

          <button
            type="submit"
            disabled={loading}
            className="w-full h-10 rounded-none font-bold text-xs font-mono uppercase tracking-wider bg-[var(--accent-primary)] hover:opacity-90 disabled:opacity-50 disabled:cursor-not-allowed mt-2 transition-opacity text-white dark:text-black cursor-pointer"
          >
            {loading ? "Resetting password..." : "Reset password"}
          </button>
        </form>
      </div>
    </div>
  );
}

export default function ResetPasswordPage() {
  return (
    <Suspense
      fallback={
        <div className="min-h-[calc(100vh-64px)] flex items-center justify-center">
          <div className="text-muted-foreground animate-pulse text-xs font-mono">Loading page...</div>
        </div>
      }
    >
      <ResetPasswordContent />
    </Suspense>
  );
}
