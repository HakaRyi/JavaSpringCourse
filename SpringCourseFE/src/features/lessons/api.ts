import { apiClient, type ApiResponse } from '../../lib/api';
import type {
  LearningProgressSummary,
  LessonDetail,
  LessonProgress,
  LessonSummary,
  UpdateLessonProgressPayload,
} from './types';

export async function fetchCourseLessons(courseSlug: string): Promise<LessonSummary[]> {
  const { data } = await apiClient.get<ApiResponse<LessonSummary[]>>(
    `/courses/${courseSlug}/lessons`,
  );
  return data.data;
}

export async function fetchLessonDetail(slug: string): Promise<LessonDetail> {
  const { data } = await apiClient.get<ApiResponse<LessonDetail>>(`/lessons/${slug}`);
  return data.data;
}

export async function updateLessonProgress(
  slug: string,
  payload: UpdateLessonProgressPayload,
): Promise<LessonProgress> {
  const { data } = await apiClient.put<ApiResponse<LessonProgress>>(
    `/lessons/${slug}/progress`,
    payload,
  );
  return data.data;
}

export async function fetchProgressSummary(): Promise<LearningProgressSummary> {
  const { data } =
    await apiClient.get<ApiResponse<LearningProgressSummary>>('/progress/summary');
  return data.data;
}
