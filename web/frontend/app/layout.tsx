// web/frontend/app/layout.tsx

import type { Metadata } from "next";
import { GeistSerif } from "geist/font/serif/variable";
import { GeistMono } from "geist/font/mono";
import "./globals.css";
import { AuthProvider } from "@/lib/auth";
import { Navbar } from "@/components/navbar";

export const metadata: Metadata = {
  title: "The Last Deploy — DevOps Practice Platform",
  description: "Learn Kubernetes, Docker, CI/CD and Linux by doing.",
  icons: {
    icon: "/favicon.png",
  },
};

const themeInitScript = `
(function() {
  try {
    var saved = localStorage.getItem("tld:theme");
    if (saved === "light") {
      document.documentElement.classList.remove("dark");
    } else if (saved === "dark") {
      document.documentElement.classList.add("dark");
    }
  } catch (e) {}
})();
`;

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className="dark" suppressHydrationWarning>
      <head>
        <script dangerouslySetInnerHTML={{ __html: themeInitScript }} />
      </head>
      <body suppressHydrationWarning className={`${GeistSerif.variable} ${GeistMono.variable} font-sans antialiased min-h-screen bg-background text-foreground`}>
        <AuthProvider>
          <Navbar />
          <main>{children}</main>
        </AuthProvider>
      </body>
    </html>
  );
}
