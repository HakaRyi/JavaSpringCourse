import axios, {
  AxiosError,
  type AxiosInstance,
  type InternalAxiosRequestConfig,
} from 'axios';
import type { AuthResponse } from '../features/auth/types';

export interface ApiResponse<T> {
  success: boolean;
  message: string;
  data: T;
  timestamp: string;
}

export function extractApiError(error: unknown, fallback: string): string {
  if (axios.isAxiosError(error)) {
    const serverMessage = (error.response?.data as { message?: string } | undefined)?.message;
    if (serverMessage && serverMessage.trim().length > 0) {
      return serverMessage;
    }
  }
  return fallback;
}

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8080/api/v1';

let inMemoryAccessToken: string | null = null;
let inMemoryAccessTokenExpiresAt: number | null = null;
let refreshPromise: Promise<AuthResponse | null> | null = null;

function parseJwtExpiryMs(token: string): number | null {
  try {
    const parts = token.split('.');
    if (parts.length < 2) return null;
    const base64 = parts[1].replace(/-/g, '+').replace(/_/g, '/');
    const padded = base64.padEnd(base64.length + ((4 - (base64.length % 4)) % 4), '=');
    const payload = JSON.parse(atob(padded)) as { exp?: unknown };
    return typeof payload.exp === 'number' ? payload.exp * 1000 : null;
  } catch {
    return null;
  }
}

type AuthRefreshedCallback = (auth: AuthResponse) => void;
type AuthFailedCallback = () => void;

let onAuthRefreshed: AuthRefreshedCallback | null = null;
let onAuthFailed: AuthFailedCallback | null = null;

export function getAccessToken(): string | null {
  return inMemoryAccessToken;
}

export function setAccessToken(token: string | null): void {
  inMemoryAccessToken = token;
  inMemoryAccessTokenExpiresAt = token ? parseJwtExpiryMs(token) : null;
}

export function configureAuthCallbacks(callbacks: {
  onRefreshed: AuthRefreshedCallback;
  onFailed: AuthFailedCallback;
}): void {
  onAuthRefreshed = callbacks.onRefreshed;
  onAuthFailed = callbacks.onFailed;
}

export const apiClient: AxiosInstance = axios.create({
  baseURL: API_BASE_URL,
  withCredentials: true,
  headers: {
    'Content-Type': 'application/json',
  },
  timeout: 60000,
});

// Dedicated client without interceptors to avoid infinite 401 refresh loops
const refreshClient: AxiosInstance = axios.create({
  baseURL: API_BASE_URL,
  withCredentials: true,
  headers: {
    'Content-Type': 'application/json',
  },
  timeout: 60000,
});

const AUTH_NO_REFRESH_PATHS = [
  '/auth/login',
  '/auth/register',
  '/auth/refresh',
  '/auth/logout',
];

function shouldSkipRefresh(url: string | undefined): boolean {
  if (!url) return false;
  return AUTH_NO_REFRESH_PATHS.some((path) => url.includes(path));
}

export async function requestTokenRefresh(): Promise<AuthResponse | null> {
  if (refreshPromise) {
    return refreshPromise;
  }

  refreshPromise = refreshClient
    .post<ApiResponse<AuthResponse>>('/auth/refresh')
    .then(({ data }) => {
      if (data?.success && data.data?.accessToken) {
        setAccessToken(data.data.accessToken);
        onAuthRefreshed?.(data.data);
        return data.data;
      }
      setAccessToken(null);
      onAuthFailed?.();
      return null;
    })
    .catch(() => {
      setAccessToken(null);
      onAuthFailed?.();
      return null;
    })
    .finally(() => {
      refreshPromise = null;
    });

  return refreshPromise;
}

apiClient.interceptors.request.use(async (config: InternalAxiosRequestConfig) => {
  if (
    !shouldSkipRefresh(config.url) &&
    inMemoryAccessToken &&
    inMemoryAccessTokenExpiresAt !== null &&
    Date.now() >= inMemoryAccessTokenExpiresAt - 30_000
  ) {
    await requestTokenRefresh();
  }
  if (inMemoryAccessToken && !config.headers.Authorization) {
    config.headers.Authorization = `Bearer ${inMemoryAccessToken}`;
  }
  return config;
});

type RetryableRequestConfig = InternalAxiosRequestConfig & {
  _retry?: boolean;
};

apiClient.interceptors.response.use(
  (response) => response,
  async (error: AxiosError) => {
    const originalRequest = error.config as RetryableRequestConfig | undefined;
    const status = error.response?.status;

    if (
      status !== 401 ||
      !originalRequest ||
      originalRequest._retry ||
      shouldSkipRefresh(originalRequest.url)
    ) {
      return Promise.reject(error);
    }

    originalRequest._retry = true;
    const refreshed = await requestTokenRefresh();

    if (!refreshed?.accessToken) {
      return Promise.reject(error);
    }

    originalRequest.headers.Authorization = `Bearer ${refreshed.accessToken}`;
    return apiClient(originalRequest);
  },
);
