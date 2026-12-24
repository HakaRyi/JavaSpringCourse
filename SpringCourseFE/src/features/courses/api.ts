import { apiClient, type ApiResponse } from '../../lib/api';
import type { Course, CourseDetail, CourseLevel } from './types';

export interface CourseQueryParams {
  level?: CourseLevel | 'ALL';
  q?: string;
}

export async function fetchCourses(params: CourseQueryParams): Promise<Course[]> {
  const query: Record<string, string> = {};
  if (params.level && params.level !== 'ALL') {
    query.level = params.level;
  }
  if (params.q && params.q.trim().length > 0) {
    query.q = params.q.trim();
  }
  const { data } = await apiClient.get<ApiResponse<Course[]>>('/courses', { params: query });
  return data.data;
}

export async function fetchCourseBySlug(slug: string): Promise<CourseDetail> {
  const { data } = await apiClient.get<ApiResponse<CourseDetail>>(`/courses/${slug}`);
  return data.data;
}
