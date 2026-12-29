import { apiClient, type ApiResponse } from '../../lib/api';
import type {
  QuizAttemptDetail,
  QuizDetail,
  QuizSummary,
  QuizType,
  SubmitQuizAttemptPayload,
} from './types';

export async function fetchQuizzes(params?: {
  type?: QuizType;
  courseSlug?: string;
}): Promise<QuizSummary[]> {
  const searchParams = new URLSearchParams();
  if (params?.type) searchParams.set('type', params.type);
  if (params?.courseSlug) searchParams.set('courseSlug', params.courseSlug);
  const query = searchParams.toString();
  const { data } = await apiClient.get<ApiResponse<QuizSummary[]>>(
    `/quizzes${query ? `?${query}` : ''}`,
  );
  return data.data;
}

export async function fetchCourseQuizzes(courseSlug: string): Promise<QuizSummary[]> {
  const { data } = await apiClient.get<ApiResponse<QuizSummary[]>>(
    `/courses/${encodeURIComponent(courseSlug)}/quizzes`,
  );
  return data.data;
}

export async function fetchQuizDetail(slug: string): Promise<QuizDetail> {
  const { data } = await apiClient.get<ApiResponse<QuizDetail>>(
    `/quizzes/${encodeURIComponent(slug)}`,
  );
  return data.data;
}

export async function submitQuizAttempt(
  slug: string,
  payload: SubmitQuizAttemptPayload,
): Promise<QuizAttemptDetail> {
  const { data } = await apiClient.post<ApiResponse<QuizAttemptDetail>>(
    `/quizzes/${encodeURIComponent(slug)}/attempts`,
    payload,
  );
  return data.data;
}

export async function fetchQuizAttemptDetail(
  slug: string,
  attemptId: number,
): Promise<QuizAttemptDetail> {
  const { data } = await apiClient.get<ApiResponse<QuizAttemptDetail>>(
    `/quizzes/${encodeURIComponent(slug)}/attempts/${attemptId}`,
  );
  return data.data;
}
