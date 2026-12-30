import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '../../../lib/auth';
import {
  fetchCourseLessons,
  fetchLessonDetail,
  fetchProgressSummary,
  updateLessonProgress,
} from '../api';
import type { UpdateLessonProgressPayload } from '../types';

export function useCourseLessons(courseSlug: string | undefined) {
  const { user } = useAuth();
  return useQuery({
    queryKey: ['course-lessons', courseSlug, user?.id ?? 'guest'],
    queryFn: () => fetchCourseLessons(courseSlug!),
    enabled: Boolean(courseSlug),
  });
}

export function useLessonDetail(slug: string | undefined) {
  const { user, isAuthenticated } = useAuth();
  return useQuery({
    queryKey: ['lesson', slug, user?.id ?? 'guest'],
    queryFn: () => fetchLessonDetail(slug!),
    enabled: Boolean(slug) && isAuthenticated,
  });
}

export function useProgressSummary() {
  const { user, isAuthenticated } = useAuth();
  return useQuery({
    queryKey: ['progress-summary', user?.id ?? 'guest'],
    queryFn: () => fetchProgressSummary(),
    enabled: isAuthenticated,
  });
}

export function useUpdateLessonProgress(lessonSlug: string | undefined) {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (payload: UpdateLessonProgressPayload) => {
      if (!lessonSlug) {
        return Promise.reject(new Error('Thiếu mã bài học'));
      }
      return updateLessonProgress(lessonSlug, payload);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['lesson', lessonSlug] });
      queryClient.invalidateQueries({ queryKey: ['course-lessons'] });
      queryClient.invalidateQueries({ queryKey: ['course'] });
      queryClient.invalidateQueries({ queryKey: ['courses'] });
      queryClient.invalidateQueries({ queryKey: ['progress-summary'] });
      queryClient.invalidateQueries({ queryKey: ['quizzes'] });
      queryClient.invalidateQueries({ queryKey: ['course-quizzes'] });
      queryClient.invalidateQueries({ queryKey: ['quiz'] });
    },
  });
}
