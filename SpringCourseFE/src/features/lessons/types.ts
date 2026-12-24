export type CheckinQuestionType = 'PREDICTION' | 'REFLECTION' | 'DEBUGGING';

export interface LessonSummary {
  id: number;
  slug: string;
  lessonOrder: number;
  title: string;
  summary: string;
  estimatedMinutes: number;
  teachingGoal: string;
  problemStatement: string;
  completed: boolean;
}

export interface LessonCheckin {
  id: number;
  questionOrder: number;
  questionType: CheckinQuestionType;
  question: string;
  hint: string | null;
  answer: string;
}

export interface LessonProgress {
  lessonSlug: string;
  learnerKey: string;
  completed: boolean;
  personalNotes: string | null;
  completedAt: string | null;
  updatedAt: string | null;
}

export interface LessonDetail {
  id: number;
  slug: string;
  courseSlug: string;
  courseTitle: string;
  courseModuleOrder: number;
  lessonOrder: number;
  title: string;
  summary: string;
  estimatedMinutes: number;
  teachingGoal: string;
  problemStatement: string;
  contentMarkdown: string;
  keyTakeaways: string[];
  checkins: LessonCheckin[];
  progress: LessonProgress;
  previousLessonSlug: string | null;
  nextLessonSlug: string | null;
}

export interface UpdateLessonProgressPayload {
  completed: boolean;
  personalNotes: string;
}

export interface CourseProgressItem {
  courseSlug: string;
  courseTitle: string;
  moduleOrder: number;
  totalLessons: number;
  completedLessons: number;
  progressPercent: number;
}

export interface LearningProgressSummary {
  learnerKey: string;
  totalCourses: number;
  totalLessons: number;
  completedLessons: number;
  overallProgressPercent: number;
  nextRecommendedCourseSlug: string | null;
  nextRecommendedLessonSlug: string | null;
  nextRecommendedLessonTitle: string | null;
  courses: CourseProgressItem[];
}

export const CHECKIN_TYPE_META: Record<
  CheckinQuestionType,
  { label: string; description: string; badgeClassName: string }
> = {
  PREDICTION: {
    label: 'Dự đoán',
    description: 'Đoán trước hành vi của hệ thống trước khi xem đáp án.',
    badgeClassName: 'bg-[var(--accent-info-bg)] text-[var(--accent-info-text)]',
  },
  REFLECTION: {
    label: 'Suy ngẫm',
    description: 'Tự diễn giải lại nguyên nhân gốc bằng ngôn ngữ của bạn.',
    badgeClassName: 'bg-[var(--accent-secondary-bg)] text-[var(--accent-secondary-text)]',
  },
  DEBUGGING: {
    label: 'Gỡ lỗi',
    description: 'Phân tích tình huống lỗi thực tế và tìm cách khắc phục.',
    badgeClassName: 'bg-[var(--accent-warning-bg)] text-[var(--accent-warning-text)]',
  },
};
