import { useQuery } from '@tanstack/react-query';
import { useAuth } from '../../../lib/auth';
import { fetchCourseBySlug, fetchCourses } from '../api';
import type { CourseLevel } from '../types';

export function useCourses(filters: { level?: CourseLevel | 'ALL'; q?: string } = {}) {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['courses', filters.level ?? 'ALL', filters.q ?? '', user?.id ?? 'guest'],
    queryFn: () =>
      fetchCourses({
        level: filters.level,
        q: filters.q,
      }),
  });
}

export function useCourseDetail(slug: string | undefined) {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['course', slug, user?.id ?? 'guest'],
    queryFn: () => fetchCourseBySlug(slug!),
    enabled: Boolean(slug),
  });
}
