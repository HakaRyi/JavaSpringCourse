import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useState,
  type ReactNode,
} from 'react';
import { useQueryClient } from '@tanstack/react-query';
import {
  configureAuthCallbacks,
  requestTokenRefresh,
  setAccessToken,
} from './api';
import { loginApi, logoutApi, registerApi } from '../features/auth/api';
import type {
  AuthResponse,
  AuthUser,
  LoginPayload,
  RegisterPayload,
} from '../features/auth/types';

interface AuthContextValue {
  user: AuthUser | null;
  isAuthenticated: boolean;
  isBootstrapping: boolean;
  login: (payload: LoginPayload) => Promise<AuthUser>;
  register: (payload: RegisterPayload) => Promise<AuthUser>;
  logout: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const queryClient = useQueryClient();
  const [user, setUser] = useState<AuthUser | null>(null);
  const [isBootstrapping, setIsBootstrapping] = useState(true);

  const applyAuthSession = useCallback(
    (auth: AuthResponse) => {
      setAccessToken(auth.accessToken);
      setUser(auth.user);
      queryClient.invalidateQueries({ queryKey: ['courses'] });
      queryClient.invalidateQueries({ queryKey: ['course'] });
      queryClient.invalidateQueries({ queryKey: ['course-lessons'] });
      queryClient.invalidateQueries({ queryKey: ['progress-summary'] });
      queryClient.invalidateQueries({ queryKey: ['quizzes'] });
      queryClient.invalidateQueries({ queryKey: ['course-quizzes'] });
      queryClient.invalidateQueries({ queryKey: ['quiz'] });
    },
    [queryClient],
  );

  const clearAuthSession = useCallback(() => {
    setAccessToken(null);
    setUser(null);
    queryClient.removeQueries({ queryKey: ['progress-summary'] });
    queryClient.removeQueries({ queryKey: ['lesson'] });
    queryClient.removeQueries({ queryKey: ['ai-chat'] });
    queryClient.removeQueries({ queryKey: ['quiz'] });
    queryClient.invalidateQueries({ queryKey: ['courses'] });
    queryClient.invalidateQueries({ queryKey: ['course'] });
    queryClient.invalidateQueries({ queryKey: ['course-lessons'] });
    queryClient.invalidateQueries({ queryKey: ['quizzes'] });
    queryClient.invalidateQueries({ queryKey: ['course-quizzes'] });
  }, [queryClient]);

  useEffect(() => {
    configureAuthCallbacks({
      onRefreshed: (auth) => {
        setAccessToken(auth.accessToken);
        setUser(auth.user);
        queryClient.invalidateQueries({ queryKey: ['courses'] });
        queryClient.invalidateQueries({ queryKey: ['course'] });
        queryClient.invalidateQueries({ queryKey: ['course-lessons'] });
        queryClient.invalidateQueries({ queryKey: ['quizzes'] });
        queryClient.invalidateQueries({ queryKey: ['course-quizzes'] });
        queryClient.invalidateQueries({ queryKey: ['quiz'] });
      },
      onFailed: () => {
        setAccessToken(null);
        setUser(null);
      },
    });

    let active = true;
    requestTokenRefresh().finally(() => {
      if (active) {
        setIsBootstrapping(false);
      }
    });

    return () => {
      active = false;
    };
  }, [queryClient]);

  const login = useCallback(
    async (payload: LoginPayload): Promise<AuthUser> => {
      const auth = await loginApi(payload);
      applyAuthSession(auth);
      return auth.user;
    },
    [applyAuthSession],
  );

  const register = useCallback(
    async (payload: RegisterPayload): Promise<AuthUser> => {
      const auth = await registerApi(payload);
      applyAuthSession(auth);
      return auth.user;
    },
    [applyAuthSession],
  );

  const logout = useCallback(async (): Promise<void> => {
    try {
      await logoutApi();
    } finally {
      clearAuthSession();
    }
  }, [clearAuthSession]);

  return (
    <AuthContext.Provider
      value={{
        user,
        isAuthenticated: user !== null,
        isBootstrapping,
        login,
        register,
        logout,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth phải được dùng bên trong AuthProvider');
  }
  return context;
}
