export interface AuthUser {
  id: number;
  email: string;
  fullName: string;
  learningGoal: string | null;
  role: 'LEARNER' | 'ADMIN';
  createdAt: string;
}

export interface AuthResponse {
  accessToken: string;
  accessTokenExpiresInSeconds: number;
  user: AuthUser;
}

export interface LoginPayload {
  email: string;
  password: string;
}

export interface RegisterPayload {
  fullName: string;
  email: string;
  password: string;
  learningGoal?: string;
}

export const LEARNING_GOAL_OPTIONS = [
  'Sinh viên CNTT chuẩn bị thực tập',
  'Người chuyển ngành sang Java Backend',
  'Nâng cao Spring Boot 4.2 & Production',
] as const;
