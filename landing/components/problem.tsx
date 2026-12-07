"use client";

export default function Problem() {
  const pains = [
    {
      icon: (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <polygon points="5 3 19 12 5 21 5 3" />
        </svg>
      ),
      title: "Watch hours of video tutorials",
      description: "Passive consumption that feels like progress but isn't. You finish a 10-hour course and still can't debug a real incident.",
      color: "#ef4444",
    },
    {
      icon: (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <polyline points="4 17 10 11 4 5" />
          <line x1="12" y1="19" x2="20" y2="19" />
        </svg>
      ),
      title: "Copy commands without understanding",
      description: "Follow along, paste, move on — nothing sticks. You're memorizing keystrokes, not building production intuition.",
      color: "#f97316",
    },
    {
      icon: (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <circle cx="12" cy="12" r="10" />
          <line x1="12" y1="8" x2="12" y2="12" />
          <line x1="12" y1="16" x2="12.01" y2="16" />
        </svg>
      ),
      title: "Finish courses, still unprepared",
      description: "Real incidents don't follow a script. Multiple-choice quizzes can't simulate a broken production system at 2am.",
      color: "#eab308",
    },
    {
      icon: (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <line x1="12" y1="1" x2="12" y2="23" />
          <path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6" />
        </svg>
      ),
      title: "Expensive cloud environments",
      description: "Pay per month for locked cloud VMs you can't customize, inspect offline, or practice with on your own hardware.",
      color: "#ec4899",
    },
  ];

  return (
    <section
      className="section-divider"
      style={{ padding: "96px 24px", position: "relative", overflow: "hidden" }}
    >
      {/* Ambient background */}
      <div style={{
        position: "absolute",
        top: "50%",
        left: "50%",
        transform: "translate(-50%, -50%)",
        width: "800px",
        height: "400px",
        background: "radial-gradient(ellipse, rgba(239,68,68,0.04) 0%, transparent 70%)",
        pointerEvents: "none",
      }} />

      <div style={{ maxWidth: "1100px", margin: "0 auto", position: "relative", zIndex: 1 }}>
        {/* Header */}
        <div style={{ textAlign: "center", marginBottom: "64px" }}>
          <div style={{ marginBottom: "16px" }}>
            <span className="section-badge" style={{
              borderColor: "rgba(239,68,68,0.25)",
              background: "rgba(239,68,68,0.06)",
              color: "#f87171",
            }}>
              The Problem
            </span>
          </div>
          <h2 style={{
            fontSize: "clamp(28px, 4vw, 48px)",
            fontWeight: 800,
            letterSpacing: "-0.03em",
            lineHeight: 1.1,
            marginBottom: "16px",
            color: "var(--color-landing-heading, #f0f0ff)",
          }}>
            DevOps education is{" "}
            <span style={{
              background: "linear-gradient(135deg, #ef4444, #f97316)",
              WebkitBackgroundClip: "text",
              WebkitTextFillColor: "transparent",
              backgroundClip: "text",
            }}>
              broken
            </span>
          </h2>
          <p style={{
            fontSize: "18px",
            color: "var(--color-landing-subtext, #8888aa)",
            maxWidth: "500px",
            margin: "0 auto",
            lineHeight: 1.6,
          }}>
            Current approaches leave engineers unprepared for what actually matters.
          </p>
        </div>

        {/* Pain matrix (open architectural grid) */}
        <div className="relative overflow-visible">
          <div className="matrix-line-v left-1/2 hidden md:block" />
          <div className="grid grid-cols-1 md:grid-cols-2">
            {pains.map((pain, idx) => (
              <div key={pain.title} className="relative p-2.5">
                <div className="matrix-hover-cell" style={{ padding: "24px", height: "100%", cursor: "default" }}>
                  <div style={{
                    display: "inline-flex",
                    alignItems: "center",
                    justifyContent: "center",
                    width: "36px",
                    height: "36px",
                    borderRadius: "0px",
                    background: `${pain.color}12`,
                    border: `1px solid ${pain.color}30`,
                    fontFamily: "var(--font-mono)",
                    fontSize: "11px",
                    fontWeight: 700,
                    color: pain.color,
                    marginBottom: "16px",
                    letterSpacing: "-0.02em",
                  }}>
                    {pain.icon}
                  </div>
                  <h3 style={{
                    fontSize: "16px",
                    fontWeight: 700,
                    color: "var(--color-landing-heading)",
                    marginBottom: "8px",
                    lineHeight: 1.3,
                  }}>
                    {pain.title}
                  </h3>
                  <p style={{
                    fontSize: "13px",
                    color: "var(--color-landing-subtext)",
                    lineHeight: 1.65,
                  }}>
                    {pain.description}
                  </p>
                </div>
                {idx < 2 && <div className="matrix-line-h bottom-0 hidden md:block" />}
              </div>
            ))}
          </div>
        </div>

        {/* Bridge callout */}
        <div style={{
          marginTop: "48px",
          paddingTop: "24px",
          borderTop: "1px solid var(--color-border)",
          textAlign: "center",
        }}>
          <p style={{ fontSize: "16px", color: "var(--color-landing-body)", lineHeight: 1.6 }}>
            <span style={{ color: "var(--color-primary)", fontWeight: 700 }}>
              The Last Deploy
            </span>{" "}
            is the missing bridge between passive tutorials and real-world systems mastery.
          </p>
        </div>
      </div>
    </section>
  );
}
