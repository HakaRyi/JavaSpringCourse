import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import axios from 'axios';
import { useAuth } from '../../../lib/auth';
import {
  fetchCourseQuizzes,
  fetchQuizAttemptDetail,
  fetchQuizDetail,
  fetchQuizzes,
  submitQuizAttempt,
} from '../api';
import type { SubmitQuizAttemptPayload } from '../types';

export function useExams() {
  const { user, isBootstrapping } = useAuth();
  return useQuery({
    queryKey: ['quizzes', 'EXAM', user?.id ?? 'guest'],
    queryFn: () => fetchQuizzes({ type: 'EXAM' }),
    enabled: !isBootstrapping,
  });
}

export function useCourseQuizzes(courseSlug: string | undefined) {
  const { user, isBootstrapping } = useAuth();
  return useQuery({
    queryKey: ['course-quizzes', courseSlug, user?.id ?? 'guest'],
    queryFn: () => fetchCourseQuizzes(courseSlug!),
    enabled: Boolean(courseSlug) && !isBootstrapping,
  });
}

export function useQuizDetail(slug: string | undefined) {
  const { user, isBootstrapping } = useAuth();
  return useQuery({
    queryKey: ['quiz', slug, user?.id ?? 'guest'],
    queryFn: () => fetchQuizDetail(slug!),
    enabled: Boolean(slug) && !isBootstrapping,
    retry: (failureCount, error) => {
      if (axios.isAxiosError(error)) {
        const status = error.response?.status;
        if (status === 401 || status === 403 || status === 404) {
          return false;
        }
      }
      return failureCount < 2;
    },
  });
}

export function useQuizAttemptDetail(
  slug: string | undefined,
  attemptId: number | null,
) {
  return useQuery({
    queryKey: ['quiz-attempt', slug, attemptId],
    queryFn: () => fetchQuizAttemptDetail(slug!, attemptId!),
    enabled: Boolean(slug && attemptId),
  });
}

export function useSubmitQuizAttempt(slug: string | undefined) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (payload: SubmitQuizAttemptPayload) =>
      submitQuizAttempt(slug!, payload),
    onSuccess: (attempt) => {
      queryClient.invalidateQueries({ queryKey: ['quizzes'] });
      queryClient.invalidateQueries({ queryKey: ['course-quizzes'] });
      if (slug) {
        queryClient.invalidateQueries({ queryKey: ['quiz', slug] });
        queryClient.setQueryData(['quiz-attempt', slug, attempt.id], attempt);
      }
    },
  });
}
