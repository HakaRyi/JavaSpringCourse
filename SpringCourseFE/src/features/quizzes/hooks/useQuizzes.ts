import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import {
  fetchCourseQuizzes,
  fetchQuizAttemptDetail,
  fetchQuizDetail,
  fetchQuizzes,
  submitQuizAttempt,
} from '../api';
import type { SubmitQuizAttemptPayload } from '../types';

export function useExams() {
  return useQuery({
    queryKey: ['quizzes', 'EXAM'],
    queryFn: () => fetchQuizzes({ type: 'EXAM' }),
  });
}

export function useCourseQuizzes(courseSlug: string | undefined) {
  return useQuery({
    queryKey: ['course-quizzes', courseSlug],
    queryFn: () => fetchCourseQuizzes(courseSlug!),
    enabled: Boolean(courseSlug),
  });
}

export function useQuizDetail(slug: string | undefined) {
  return useQuery({
    queryKey: ['quiz', slug],
    queryFn: () => fetchQuizDetail(slug!),
    enabled: Boolean(slug),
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
