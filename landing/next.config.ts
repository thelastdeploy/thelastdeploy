import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  experimental: {
    agentUpgrade: "security",
  },
  async redirects() {
    return [
      // /docs root → welcome page
      {
        source: "/docs",
        destination: "/docs/introduction/welcome",
        permanent: false,
      },
    ];
  },
};

export default nextConfig;
