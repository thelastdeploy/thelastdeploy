// web/frontend/app/forgot-password/page.tsx

"use client";

import { useState } from "react";
import Link from "next/link";
import { AlertCircle, Mail } from "lucide-react";
import { api } from "@/lib/api";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";

export default function ForgotPasswordPage() {
  const [email, setEmail] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [message, setMessage] = useState<string | null>(null);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setMessage(null);
    setLoading(true);
    try {
      const res = await api.forgotPassword(email);
      setMessage(res.detail);
    } catch (err: unknown) {
      setError(err instanceof Error ? err.message : "Failed to request password reset");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-[calc(100vh-64px)] flex items-center justify-center px-4 py-12">
      <div className="w-full max-w-sm">
        <div className="mb-8 pb-5 border-b border-border/60">
          <div className="mb-4 relative inline-block">
            <img src="/logo-light.png" alt="Logo" className="h-12 w-auto object-contain block dark:hidden" />
            <img src="/logo-dark.png" alt="Logo" className="h-12 w-auto object-contain hidden dark:block" />
          </div>
          <h1 className="text-2xl font-black tracking-tight text-foreground">Forgot password</h1>
          <p className="text-muted-foreground text-xs font-mono mt-1">
            Enter your email to receive a password reset link
          </p>
        </div>

        {message ? (
          <div className="border border-border bg-background/80 p-6 rounded-none text-center space-y-5">
            <div className="w-12 h-12 mx-auto rounded-none bg-emerald-500/10 flex items-center justify-center border border-emerald-500/25 text-emerald-500">
              <Mail className="w-5 h-5" />
            </div>
            <p className="text-muted-foreground text-xs font-mono leading-relaxed">
              {message}
            </p>
            <Link
              href="/login"
              className="inline-flex items-center justify-center w-full h-10 rounded-none font-bold text-xs font-mono uppercase tracking-wider bg-[var(--accent-primary)] hover:opacity-90 transition-opacity text-white dark:text-black"
            >
              Back to Log in
            </Link>
          </div>
        ) : (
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
              {loading ? "Sending reset link..." : "Send reset link"}
            </button>

            <div className="text-center pt-2">
              <Link href="/login" className="text-xs font-mono font-semibold hover:underline text-[var(--accent-primary)]">
                Back to Log in
              </Link>
            </div>
          </form>
        )}
      </div>
    </div>
  );
}
