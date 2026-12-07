"use client";

import { APP_URL } from "@/lib/constants";

export default function StartPracticing() {
  return (
    <section
      id="start-practicing"
      style={{
        position: "relative",
        padding: "80px 24px",
        overflow: "hidden",
      }}
    >
      {/* Section divider top */}
      <div className="section-divider" style={{ marginBottom: "80px" }} />

      {/* Background glow */}
      <div
        className="animate-float-slow"
        style={{
          position: "absolute",
          top: "50%",
          left: "50%",
          transform: "translate(-50%, -50%)",
          width: "800px",
          height: "400px",
          background: "radial-gradient(ellipse, rgba(34,197,94,0.07) 0%, transparent 70%)",
          filter: "blur(60px)",
          pointerEvents: "none",
        }}
      />

      <div
        style={{
          position: "relative",
          zIndex: 10,
          maxWidth: "900px",
          margin: "0 auto",
        }}
      >
        {/* Open architectural CTA block */}
        <div
          style={{
            padding: "clamp(24px, 4vw, 48px) 0",
            position: "relative",
            display: "flex",
            flexDirection: "column",
            alignItems: "center",
            textAlign: "center",
            gap: "0",
          }}
        >

          {/* Headline */}
          <h2
            style={{
              position: "relative",
              zIndex: 1,
              fontSize: "clamp(30px, 5vw, 56px)",
              fontWeight: 800,
              letterSpacing: "-0.04em",
              lineHeight: 1.08,
              marginBottom: "18px",
              color: "var(--color-landing-heading, #f0f0ff)",
            }}
          >
            Ready to master{" "}
            <span style={{
              background: "linear-gradient(135deg, #22c55e 0%, #86efac 60%, #22c55e 100%)",
              WebkitBackgroundClip: "text",
              WebkitTextFillColor: "transparent",
              backgroundClip: "text",
              backgroundSize: "200% auto",
              animation: "gradient-shift 4s ease infinite",
            }}>
              real infrastructure?
            </span>
          </h2>

          {/* Description */}
          <p style={{
            position: "relative",
            zIndex: 1,
            fontSize: "clamp(15px, 2vw, 18px)",
            color: "var(--color-landing-subtext, #8888aa)",
            lineHeight: 1.7,
            maxWidth: "540px",
            marginBottom: "40px",
          }}>
            Spin up isolated container labs, troubleshoot real-world failures, and verify your fixes. 100% disposable sandboxes with zero host impact.
          </p>

          {/* Stats row */}
          <div style={{
            position: "relative",
            zIndex: 1,
            display: "flex",
            flexWrap: "wrap",
            justifyContent: "center",
            gap: "32px",
            marginBottom: "44px",
          }}>
            {[
              { value: "7+", label: "Learning Tracks" },
              { value: "100%", label: "Open Source" },
              { value: "$0", label: "Cloud Fees" },
            ].map(stat => (
              <div key={stat.label} style={{ textAlign: "center" }}>
                <div style={{
                  fontSize: "clamp(22px, 3vw, 32px)",
                  fontWeight: 800,
                  letterSpacing: "-0.04em",
                  background: "linear-gradient(135deg, #22c55e, #86efac)",
                  WebkitBackgroundClip: "text",
                  WebkitTextFillColor: "transparent",
                  backgroundClip: "text",
                  lineHeight: 1,
                  marginBottom: "4px",
                }}>
                  {stat.value}
                </div>
                <div style={{ fontSize: "12px", color: "var(--color-landing-subtext, #5a5a7a)", letterSpacing: "0.04em", fontWeight: 500 }}>
                  {stat.label}
                </div>
              </div>
            ))}
          </div>

          {/* CTA Buttons */}
          <div style={{ position: "relative", zIndex: 1, display: "flex", flexDirection: "column", alignItems: "center", gap: "16px" }}>
            <div style={{ display: "flex", gap: "14px", flexWrap: "wrap", justifyContent: "center" }}>
              <a
                href={`${APP_URL}/register`}
                style={{
                  display: "inline-flex",
                  alignItems: "center",
                  justifyContent: "center",
                  gap: "10px",
                  padding: "14px 32px",
                  fontSize: "13px",
                  fontFamily: "var(--font-mono)",
                  textTransform: "uppercase",
                  letterSpacing: "0.04em",
                  fontWeight: 700,
                  color: "#ffffff",
                  background: "var(--color-primary)",
                  borderRadius: "0px",
                  textDecoration: "none",
                  transition: "opacity 0.15s ease",
                }}
                onMouseEnter={e => {
                  (e.currentTarget as HTMLElement).style.opacity = "0.9";
                }}
                onMouseLeave={e => {
                  (e.currentTarget as HTMLElement).style.opacity = "1";
                }}
              >
                {/* Arrow icon */}
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" width="18" height="18">
                  <line x1="5" y1="12" x2="19" y2="12" />
                  <polyline points="12 5 19 12 12 19" />
                </svg>
                Create Free Account & Start
              </a>

              <a
                href="#install"
                style={{
                  display: "inline-flex",
                  alignItems: "center",
                  justifyContent: "center",
                  gap: "8px",
                  padding: "14px 28px",
                  fontSize: "13px",
                  fontFamily: "var(--font-mono)",
                  textTransform: "uppercase",
                  letterSpacing: "0.04em",
                  fontWeight: 600,
                  color: "var(--color-landing-btn-secondary-text)",
                  background: "var(--color-landing-btn-secondary-bg)",
                  border: "1px solid var(--color-border)",
                  borderRadius: "0px",
                  textDecoration: "none",
                  transition: "border-color 0.15s ease",
                }}
                onMouseEnter={e => {
                  (e.currentTarget as HTMLElement).style.borderColor = "var(--color-primary)";
                }}
                onMouseLeave={e => {
                  (e.currentTarget as HTMLElement).style.borderColor = "var(--color-border)";
                }}
              >
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <polyline points="4 17 10 11 4 5" />
                  <line x1="12" y1="19" x2="20" y2="19" />
                </svg>
                Install CLI (tld)
              </a>
            </div>

            <p style={{
              marginTop: "4px",
              fontSize: "13px",
              color: "var(--color-landing-subtext, #5a5a7a)",
              letterSpacing: "0.02em",
            }}>
              Free forever · 100% disposable container sandboxes · Save XP & badges
            </p>
          </div>

          {/* Bottom accent */}
          <div style={{
            position: "absolute",
            bottom: 0,
            left: "20%",
            right: "20%",
            height: "1px",
            background: "linear-gradient(90deg, transparent, rgba(34,197,94,0.25), transparent)",
          }} />
        </div>
      </div>
    </section>
  );
}
