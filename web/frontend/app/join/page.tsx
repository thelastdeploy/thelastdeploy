// web/frontend/app/join/page.tsx

"use client";

import { useEffect, useRef, useState, Suspense } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { useAuth } from "@/lib/auth";
import { api } from "@/lib/api";
import { buildOrgHandoffUrl, setToken } from "@/lib/api/client";
import { InvitationVerifyResponse } from "@/lib/types";
import { Button } from "@/components/ui/button";
import { Building2, GraduationCap, ArrowRight, AlertCircle, KeyRound, Clock, Mail } from "lucide-react";
import Link from "next/link";

function parseInitialCodeChars(code: string): string[] {
  const cleaned = code
    .trim()
    .toUpperCase()
    .replace(/^TLD-?/i, "")
    .replace(/[^A-Z0-9]/g, "")
    .slice(0, 8);
  return Array.from({ length: 8 }, (_, idx) => cleaned[idx] || "");
}

function JoinContent() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const { user } = useAuth();

  const tokenParam = searchParams.get("token") || "";
  const codeParam = searchParams.get("code") || "";

  const [codeChars, setCodeChars] = useState<string[]>(() => parseInitialCodeChars(codeParam));
  const [useManualCode, setUseManualCode] = useState<boolean>(() => !tokenParam);
  const [loading, setLoading] = useState(false);
  const [verifying, setVerifying] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [invitation, setInvitation] = useState<InvitationVerifyResponse | null>(null);

  const inputRefs = useRef<Array<HTMLInputElement | null>>([]);

  useEffect(() => {
    if (tokenParam) {
      setUseManualCode(false);
      verifyByTokenOrCode({ token: tokenParam });
    } else if (codeParam) {
      const chars = parseInitialCodeChars(codeParam);
      setCodeChars(chars);
      setUseManualCode(true);
      const joined = chars.join("");
      if (joined.length === 8) {
        verifyByTokenOrCode({ code: `${joined.slice(0, 4)}-${joined.slice(4)}` });
      }
    }
  }, [tokenParam, codeParam]);

  const verifyByTokenOrCode = async (opts: { token?: string; code?: string }) => {
    setVerifying(true);
    setError(null);
    try {
      const res = await api.verifyInvitation(opts.token, opts.code);
      if (!res.valid) {
        setError("This invitation is invalid or has expired.");
        setInvitation(null);
      } else {
        setInvitation(res);
      }
    } catch (err: any) {
      setError(err.message || "Failed to verify invitation. Please check your code or link.");
      setInvitation(null);
    } finally {
      setVerifying(false);
    }
  };

  const handleCharChange = (index: number, rawValue: string) => {
    const clean = rawValue.toUpperCase().replace(/[^A-Z0-9]/g, "");
    if (!clean) {
      const next = [...codeChars];
      next[index] = "";
      setCodeChars(next);
      setInvitation(null);
      setError(null);
      return;
    }

    if (clean.length > 1) {
      const chars = parseInitialCodeChars(rawValue);
      setCodeChars(chars);
      const nextFocus = Math.min(chars.filter(Boolean).length, 7);
      inputRefs.current[nextFocus]?.focus();
      const joined = chars.join("");
      if (joined.length === 8) {
        verifyByTokenOrCode({ code: `${joined.slice(0, 4)}-${joined.slice(4)}` });
      }
      return;
    }

    const next = [...codeChars];
    next[index] = clean[0];
    setCodeChars(next);
    setError(null);
    if (index < 7) {
      inputRefs.current[index + 1]?.focus();
    }
    const joined = next.join("");
    if (joined.length === 8) {
      verifyByTokenOrCode({ code: `${joined.slice(0, 4)}-${joined.slice(4)}` });
    } else {
      setInvitation(null);
    }
  };

  const handleKeyDown = (index: number, e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === "Backspace" && !codeChars[index] && index > 0) {
      inputRefs.current[index - 1]?.focus();
    } else if (e.key === "ArrowLeft" && index > 0) {
      inputRefs.current[index - 1]?.focus();
    } else if (e.key === "ArrowRight" && index < 7) {
      inputRefs.current[index + 1]?.focus();
    } else if (e.key === "Enter") {
      const joined = codeChars.join("");
      if (joined.length === 8) {
        verifyByTokenOrCode({ code: `${joined.slice(0, 4)}-${joined.slice(4)}` });
      }
    }
  };

  const handlePaste = (e: React.ClipboardEvent<HTMLInputElement>) => {
    e.preventDefault();
    const pasted = e.clipboardData.getData("text");
    const chars = parseInitialCodeChars(pasted);
    setCodeChars(chars);
    const nextFocus = Math.min(chars.filter(Boolean).length, 7);
    inputRefs.current[nextFocus]?.focus();
    const joined = chars.join("");
    if (joined.length === 8) {
      verifyByTokenOrCode({ code: `${joined.slice(0, 4)}-${joined.slice(4)}` });
    }
  };

  const handleRedeem = async () => {
    if (!invitation) return;
    setLoading(true);
    setError(null);

    try {
      const joined = codeChars.join("");
      const formattedCode = joined.length === 8 ? `${joined.slice(0, 4)}-${joined.slice(4)}` : undefined;
      const res = await api.redeemInvitation(
        !useManualCode && tokenParam ? tokenParam : undefined,
        useManualCode ? formattedCode : undefined
      );

      if (res.requires_password_setup && res.onboarding_token) {
        sessionStorage.setItem("tld:onboarding_token", res.onboarding_token);
        sessionStorage.setItem("tld:onboarding_email", invitation.email);
        sessionStorage.setItem("tld:onboarding_org", invitation.organization_name);
        router.push("/join/setup");
      } else if (res.access_token) {
        setToken(res.access_token);
        api.setSelectedOrg(invitation.organization_slug);
        window.location.href = buildOrgHandoffUrl(invitation.organization_slug, "/dashboard");
      } else {
        api.setSelectedOrg(invitation.organization_slug);
        window.location.href = buildOrgHandoffUrl(invitation.organization_slug, "/dashboard");
      }
    } catch (err: any) {
      setError(err.message || "Failed to redeem invitation.");
    } finally {
      setLoading(false);
    }
  };

  const formattedExpiry =
    invitation?.expires_at && !Number.isNaN(new Date(invitation.expires_at).getTime())
      ? new Date(invitation.expires_at).toLocaleDateString()
      : null;

  const isCodeComplete = codeChars.join("").length === 8;

  return (
    <div className="min-h-[calc(100vh-64px)] flex items-center justify-center px-4 py-12 relative overflow-hidden">
      <div className="w-full max-w-lg relative z-10 space-y-6">
        {/* Header */}
        <div className="text-center space-y-2">
          <div className="inline-flex items-center justify-center p-2.5 border border-[var(--accent-primary)]/30 bg-[var(--accent-primary)]/10 text-[var(--accent-primary)] mb-1">
            <KeyRound className="h-5 w-5" />
          </div>
          <h1 className="text-2xl sm:text-3xl font-black tracking-tight text-foreground">
            Join Organization
          </h1>
          <p className="text-muted-foreground text-xs sm:text-sm max-w-sm mx-auto">
            Redeem an invitation to enter an institutional workspace or cohort.
          </p>
        </div>

        {/* Architectural Matrix Container */}
        <div className="relative border border-border bg-background/80">
          {/* Code Entry Section (shown when entering manually or no URL token) */}
          {useManualCode && (
            <div className="p-6 space-y-4 relative">
              <div>
                <h2 className="text-xs font-mono uppercase tracking-wider font-bold text-foreground">
                  Invitation Code
                </h2>
                <p className="text-xs text-muted-foreground mt-1">
                  Enter the 8-character code from your invitation email.
                </p>
              </div>

              <div className="flex flex-wrap items-center justify-center gap-2">
                <div className="flex items-center gap-1">
                  {[0, 1, 2, 3].map((i) => (
                    <input
                      key={i}
                      ref={(el) => {
                        inputRefs.current[i] = el;
                      }}
                      type="text"
                      inputMode="text"
                      maxLength={8}
                      value={codeChars[i]}
                      onChange={(e) => handleCharChange(i, e.target.value)}
                      onKeyDown={(e) => handleKeyDown(i, e)}
                      onPaste={handlePaste}
                      aria-label={`Code character ${i + 1}`}
                      className="w-9 h-10 text-center font-mono text-sm font-bold uppercase bg-muted/30 border border-border text-foreground focus:outline-none focus:border-[var(--accent-primary)] transition-colors rounded-none"
                    />
                  ))}
                </div>
                <span className="font-mono text-sm text-muted-foreground select-none">-</span>
                <div className="flex items-center gap-1">
                  {[4, 5, 6, 7].map((i) => (
                    <input
                      key={i}
                      ref={(el) => {
                        inputRefs.current[i] = el;
                      }}
                      type="text"
                      inputMode="text"
                      maxLength={8}
                      value={codeChars[i]}
                      onChange={(e) => handleCharChange(i, e.target.value)}
                      onKeyDown={(e) => handleKeyDown(i, e)}
                      onPaste={handlePaste}
                      aria-label={`Code character ${i + 1}`}
                      className="w-9 h-10 text-center font-mono text-sm font-bold uppercase bg-muted/30 border border-border text-foreground focus:outline-none focus:border-[var(--accent-primary)] transition-colors rounded-none"
                    />
                  ))}
                </div>
              </div>

              {!invitation && (
                <div className="flex justify-end">
                  <Button
                    type="button"
                    variant="outline"
                    onClick={() => {
                      const joined = codeChars.join("");
                      if (joined.length === 8) {
                        verifyByTokenOrCode({ code: `${joined.slice(0, 4)}-${joined.slice(4)}` });
                      }
                    }}
                    disabled={verifying || !isCodeComplete}
                    className="rounded-none px-4 h-9 cursor-pointer font-mono uppercase text-xs font-bold"
                  >
                    {verifying ? "Verifying..." : "Verify Code"}
                  </Button>
                </div>
              )}

              {(error || invitation) && <div className="matrix-line-h bottom-0" />}
            </div>
          )}

          {/* Verifying link state */}
          {!useManualCode && verifying && !invitation && !error && (
            <div className="p-8 text-center text-xs font-mono text-muted-foreground">
              Verifying invitation link...
            </div>
          )}

          {/* Error Banner */}
          {error && (
            <div className="p-4 bg-rose-500/10 border-b border-rose-500/20 text-rose-600 dark:text-rose-400 text-xs flex items-start gap-2">
              <AlertCircle className="h-4 w-4 shrink-0 mt-0.5" />
              <span>{error}</span>
            </div>
          )}

          {/* Verified Invitation Details */}
          {invitation && (
            <div className="p-6 space-y-5">
              <div className="flex items-center justify-between gap-3 pb-4 border-b border-border">
                <div className="flex items-center gap-2.5 min-w-0">
                  <Building2 className="h-4 w-4 text-[var(--accent-primary)] shrink-0" />
                  <span className="font-bold text-foreground text-sm truncate">
                    {invitation.organization_name}
                  </span>
                </div>
                {invitation.role && (
                  <span className="text-[10px] uppercase font-mono px-2 py-0.5 border border-[var(--accent-primary)]/30 bg-[var(--accent-primary)]/10 text-[var(--accent-primary)] font-bold shrink-0">
                    {invitation.role}
                  </span>
                )}
              </div>

              <div className="grid grid-cols-1 gap-2.5 text-xs">
                <div className="flex items-center justify-between gap-4">
                  <span className="flex items-center gap-1.5 text-muted-foreground font-mono uppercase text-[11px]">
                    <Mail className="h-3.5 w-3.5" /> Recipient
                  </span>
                  <span className="font-mono text-foreground truncate">{invitation.email}</span>
                </div>

                {invitation.cohort_name && (
                  <div className="flex items-center justify-between gap-4">
                    <span className="flex items-center gap-1.5 text-muted-foreground font-mono uppercase text-[11px]">
                      <GraduationCap className="h-3.5 w-3.5" /> Cohort
                    </span>
                    <span className="font-bold text-foreground truncate">{invitation.cohort_name}</span>
                  </div>
                )}

                {formattedExpiry && (
                  <div className="flex items-center justify-between gap-4">
                    <span className="flex items-center gap-1.5 text-muted-foreground font-mono uppercase text-[11px]">
                      <Clock className="h-3.5 w-3.5" /> Expires
                    </span>
                    <span className="font-mono text-muted-foreground">{formattedExpiry}</span>
                  </div>
                )}
              </div>

              {invitation.is_existing_user && !user && (
                <p className="text-[11px] text-amber-600 dark:text-amber-400 font-mono border-l-2 border-amber-500 pl-3 py-1">
                  An account exists for this email. Accept below to join this workspace.
                </p>
              )}

              <Button
                onClick={handleRedeem}
                disabled={loading}
                className="w-full rounded-none bg-[var(--accent-primary)] text-white dark:text-black hover:opacity-90 font-bold text-xs h-10 cursor-pointer flex items-center justify-center gap-2"
              >
                {loading ? (
                  "Activating..."
                ) : invitation.is_existing_user ? (
                  <>
                    <span>Accept &amp; Enter Workspace</span>
                    <ArrowRight className="h-4 w-4" />
                  </>
                ) : (
                  <>
                    <span>Continue to Account Setup</span>
                    <ArrowRight className="h-4 w-4" />
                  </>
                )}
              </Button>
            </div>
          )}
        </div>

        {/* Footer links */}
        <div className="text-center space-y-2">
          {!useManualCode && tokenParam && (
            <p className="text-xs text-muted-foreground">
              Have an 8-character code instead?{" "}
              <button
                type="button"
                onClick={() => {
                  setUseManualCode(true);
                  setInvitation(null);
                  setError(null);
                }}
                className="text-[var(--accent-primary)] hover:underline font-semibold cursor-pointer"
              >
                Enter Code Manually
              </button>
            </p>
          )}
          <p className="text-xs text-muted-foreground">
            Looking for your institution&apos;s access request page?{" "}
            <Link href="/request-access" className="text-[var(--accent-primary)] hover:underline font-semibold">
              Request Access
            </Link>
          </p>
        </div>
      </div>
    </div>
  );
}

export default function JoinPage() {
  return (
    <Suspense
      fallback={
        <div className="min-h-screen flex items-center justify-center text-sm font-mono text-muted-foreground">
          Loading invitation...
        </div>
      }
    >
      <JoinContent />
    </Suspense>
  );
}
