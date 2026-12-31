// web/frontend/lib/auth.tsx

"use client";

import { createContext, useCallback, useContext, useEffect, useState } from "react";
import { usePathname } from "next/navigation";
import { api } from "./api";
import { ApiError, clearToken, getStoredSelectedOrg, getToken, setToken } from "./api/client";
import { User } from "./types";
import { readCache, writeCache, CACHE_EVENT } from "./dashboard/use-dashboard-cache";

interface AuthContextType {
  user: User | null;
  loading: boolean;
  login: (token: string, deviceKey?: string) => Promise<void>;
  logout: () => void;
  refreshUser: () => Promise<void>;
}

const AuthContext = createContext<AuthContextType>({
  user: null,
  loading: true,
  login: async () => {},
  logout: () => {},
  refreshUser: async () => {},
});

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  const pathname = usePathname();

  const expireSession = useCallback(() => {
    // Clear credentials before cache listeners can start a new request.
    clearToken();
    api.logout();
    setUser(null);
    window.dispatchEvent(new Event("tld:workspace-changed"));
  }, []);

  const fetchUser = useCallback(async () => {
    const token = getToken();
    try {
      // Warm state immediately from cache if available so UI does not flicker
      const cache = readCache();
      if (cache?.user) {
        setUser(cache.user);
      }
      // Always revalidate with /me to ensure RBAC permissions and session data are 100% current
      const me = await api.getMe();
      if (getToken() !== token) return;
      setUser(me);
      if (cache) {
        writeCache({ ...cache, user: me });
      }
    } catch (error) {
      if (getToken() !== token) return;
      if (error instanceof ApiError && error.status === 401) {
        expireSession();
        return;
      }
      clearToken();
      localStorage.removeItem("device_key");
      setUser(null);
    }
  }, [expireSession]);

  const refreshUser = useCallback(async () => {
    const token = getToken();
    if (!token) return;
    const org = getStoredSelectedOrg();
    try {
      const me = await api.getMe();
      // An in-flight refresh must not restore a session after logout or replace
      // data for a newly selected workspace.
      if (getToken() !== token || getStoredSelectedOrg() !== org) return;
      setUser(me);
      const cache = readCache();
      if (cache) {
        writeCache({ ...cache, user: me });
      }
    } catch (error) {
      // Keep the session on a transient network/server failure, but not after
      // the server definitively rejects the current credentials.
      if (error instanceof ApiError && error.status === 401 && getToken() === token) {
        expireSession();
      }
    }
  }, [expireSession]);

  useEffect(() => {
    const token = getToken();
    if (token) {
      fetchUser().finally(() => setLoading(false));
    } else {
      setLoading(false);
    }
  }, [fetchUser]);

  // Revalidate user whenever the pathname changes
  useEffect(() => {
    if (pathname && getToken()) {
      refreshUser();
    }
  }, [pathname, refreshUser]);

  useEffect(() => {
    if (typeof window === "undefined") return;
    const handleUpdate = () => {
      const cache = readCache();
      if (cache?.user) {
        setUser(cache.user);
      }
    };
    window.addEventListener(CACHE_EVENT, handleUpdate);

    const handleWsChange = () => {
      refreshUser();
    };
    window.addEventListener("tld:workspace-changed", handleWsChange);

    const handleUserUpdated = () => {
      refreshUser();
    };
    window.addEventListener("tld:user-updated", handleUserUpdated);

    const handleFocus = () => {
      refreshUser();
    };
    window.addEventListener("focus", handleFocus);

    return () => {
      window.removeEventListener(CACHE_EVENT, handleUpdate);
      window.removeEventListener("tld:workspace-changed", handleWsChange);
      window.removeEventListener("tld:user-updated", handleUserUpdated);
      window.removeEventListener("focus", handleFocus);
    };
  }, [refreshUser]);

  const login = async (token: string, deviceKey?: string) => {
    setToken(token);
    if (deviceKey) localStorage.setItem("device_key", deviceKey);
    // Cache was already warmed by api.login() — just read from it
    const cache = readCache();
    if (cache?.user) {
      setUser(cache.user);
    } else {
      await fetchUser();
    }
  };

  const logout = () => {
    api.logout(); // clears token, device_key, and dashboard cache
    setUser(null);
  };

  return (
    <AuthContext.Provider value={{ user, loading, login, logout, refreshUser }}>
      {children}
    </AuthContext.Provider>
  );
}

export const useAuth = () => useContext(AuthContext);