// web/frontend/components/modules/module-detail-skeleton.tsx

export function ModuleDetailSkeleton() {
  return (
    <div className="flex flex-col h-[calc(100vh-64px)] bg-background">
      {/* Header */}
      <div className="border-b border-border px-4 py-4 flex items-center justify-between gap-4 shrink-0 bg-card">
        <div className="flex items-center gap-4">
          <div className="h-4 w-16 tld-shimmer rounded-none" />
          <div className="w-px h-4 bg-border" />
          <div className="h-5 w-14 tld-shimmer rounded-none border border-border/60" />
          <div className="h-5 w-52 tld-shimmer rounded-none" />
        </div>
        <div className="flex items-center gap-4">
          <div className="h-5 w-20 tld-shimmer rounded-none border border-border/60" />
          <div className="hidden sm:flex items-center gap-2.5">
            <div className="w-28 flex items-center gap-1">
              {Array.from({ length: 6 }).map((_, i) => (
                <div key={i} className="h-1.5 flex-1 tld-shimmer rounded-none" />
              ))}
            </div>
            <div className="h-3.5 w-8 tld-shimmer rounded-none" />
          </div>
          <div className="h-4 w-14 tld-shimmer rounded-none" />
        </div>
      </div>

      {/* Body */}
      <div className="flex flex-1 overflow-hidden">
        {/* Sidebar matching SectionSidebar with fading vertical + horizontal lines */}
        <aside className="relative w-64 shrink-0 bg-card/60 hidden md:block p-4">
          <div
            className="pointer-events-none absolute top-0 bottom-0 right-0 w-px z-20"
            style={{
              background: "linear-gradient(180deg, transparent 0%, var(--border) 12%, var(--border) 88%, transparent 100%)",
            }}
          />
          <div className="h-2.5 w-28 tld-shimmer rounded-none mb-4 ml-2" />
          <div className="flex flex-col">
            {Array.from({ length: 5 }).map((_, i) => (
              <div key={i} className="relative flex flex-col">
                <div className="relative flex items-start gap-4 px-3 py-3.5">
                  {i < 4 && (
                    <div className="absolute left-[21px] top-8 bottom-0 w-px bg-border" />
                  )}
                  <div className="w-5 h-5 rounded-full border-2 border-border bg-background shrink-0 mt-0.5 z-10 flex items-center justify-center">
                    <div className="w-2 h-2 rounded-full tld-shimmer" />
                  </div>
                  <div className="flex-1 space-y-2 pt-0.5">
                    <div className="h-3.5 tld-shimmer rounded-none w-full" />
                    <div className="h-2.5 tld-shimmer rounded-none w-2/3 opacity-75" />
                  </div>
                </div>
                {i < 4 && (
                  <div
                    className="h-px w-full pointer-events-none"
                    style={{
                      background: "linear-gradient(90deg, transparent 0%, var(--border) 18%, var(--border) 82%, transparent 100%)",
                    }}
                  />
                )}
              </div>
            ))}
          </div>
        </aside>

        {/* Content */}
        <main className="flex-1 overflow-y-auto bg-background/50">
          <div className="max-w-3xl mx-auto px-6 py-8">
            <div className="flex items-center justify-between gap-4 pb-6 mb-6 border-b border-border">
              <div className="h-7 tld-shimmer rounded-none w-2/3" />
              <div className="h-6 w-20 tld-shimmer rounded-none border border-border/60" />
            </div>

            <div className="space-y-3 mb-8">
              {Array.from({ length: 6 }).map((_, i) => (
                <div
                  key={i}
                  className="h-3.5 tld-shimmer rounded-none"
                  style={{ width: `${72 + Math.sin(i * 1.7) * 24}%` }}
                />
              ))}
            </div>

            {/* Code block placeholder */}
            <div className="border border-border bg-card p-4 mb-8 space-y-2.5">
              <div className="h-3 tld-shimmer rounded-none w-1/3" />
              <div className="h-3 tld-shimmer rounded-none w-4/5" />
              <div className="h-3 tld-shimmer rounded-none w-3/5" />
            </div>

            {/* Lab block placeholder */}
            <div className="border border-border bg-card p-5 space-y-3">
              <div className="flex items-center justify-between">
                <div className="h-4 tld-shimmer rounded-none w-44" />
                <div className="h-5 tld-shimmer rounded-none w-16" />
              </div>
              <div className="h-3 tld-shimmer rounded-none w-full" />
              <div className="h-3 tld-shimmer rounded-none w-2/3" />
            </div>
          </div>
        </main>
      </div>
    </div>
  );
}
