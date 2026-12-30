import type { CourseLevel } from '../courses/types';

export type QuizType = 'EXAM' | 'MINI_QUIZ';

export interface QuizSummary {
  id: number;
  slug: string;
  quizType: QuizType;
  title: string;
  description: string;
  courseId: number;
  courseSlug: string;
  courseTitle: string;
  courseModuleOrder: number;
  courseLevel: CourseLevel;
  afterLessonOrder: number | null;
  timeLimitMinutes: number | null;
  passScorePercent: number;
  questionCount: number;
  attemptsCount: number;
  bestScorePercent: number | null;
  passed: boolean;
  lastAttemptAt: string | null;
  courseTotalLessons: number;
  courseCompletedLessons: number;
  courseCompleted: boolean;
  unlocked: boolean;
}

export interface QuizOption {
  optionKey: string;
  contentMarkdown: string;
}

export interface QuizQuestion {
  id: number;
  questionOrder: number;
  promptMarkdown: string;
  options: QuizOption[];
  correctOptionKey: string | null;
  explanationMarkdown: string | null;
}

export interface QuizAttemptSummary {
  id: number;
  totalQuestions: number;
  correctCount: number;
  scorePercent: number;
  passed: boolean;
  durationSeconds: number;
  submittedAt: string;
}

export interface QuizDetail {
  id: number;
  slug: string;
  quizType: QuizType;
  title: string;
  description: string;
  courseId: number;
  courseSlug: string;
  courseTitle: string;
  courseModuleOrder: number;
  courseLevel: CourseLevel;
  afterLessonOrder: number | null;
  timeLimitMinutes: number | null;
  passScorePercent: number;
  questionCount: number;
  attemptsCount: number;
  bestScorePercent: number | null;
  passed: boolean;
  courseTotalLessons: number;
  courseCompletedLessons: number;
  courseCompleted: boolean;
  unlocked: boolean;
  questions: QuizQuestion[];
  recentAttempts: QuizAttemptSummary[];
}

export interface QuizAnswerSubmission {
  questionId: number;
  selectedOptionKey: string | null;
}

export interface SubmitQuizAttemptPayload {
  answers: QuizAnswerSubmission[];
  durationSeconds: number;
}

export interface QuizAttemptAnswerReview {
  questionId: number;
  questionOrder: number;
  promptMarkdown: string;
  options: QuizOption[];
  selectedOptionKey: string | null;
  correctOptionKey: string;
  isCorrect: boolean;
  explanationMarkdown: string;
}

export interface QuizAttemptDetail {
  id: number;
  quizSlug: string;
  quizTitle: string;
  quizType: QuizType;
  courseSlug: string;
  courseTitle: string;
  courseModuleOrder: number;
  afterLessonOrder: number | null;
  passScorePercent: number;
  totalQuestions: number;
  correctCount: number;
  scorePercent: number;
  passed: boolean;
  durationSeconds: number;
  submittedAt: string;
  reviews: QuizAttemptAnswerReview[];
}

export function isQuizUnlocked(
  quiz: Pick<QuizSummary, 'unlocked'>,
): boolean {
  return quiz.unlocked !== false;
}

export function formatDurationSeconds(totalSeconds: number): string {
  const safe = Math.max(0, Math.floor(totalSeconds));
  const mins = Math.floor(safe / 60);
  const secs = safe % 60;
  return `${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;
}
