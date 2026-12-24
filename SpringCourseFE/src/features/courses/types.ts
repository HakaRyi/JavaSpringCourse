import type { LessonSummary } from '../lessons/types';

export type CourseLevel = 'BEGINNER' | 'INTERMEDIATE' | 'ADVANCED';

export interface Course {
  id: number;
  slug: string;
  title: string;
  subtitle: string;
  description: string;
  level: CourseLevel;
  durationHours: number;
  lessonsCount: number;
  instructorName: string;
  thumbnailUrl: string | null;
  moduleOrder: number;
  prerequisites: string | null;
  learningOutcomes: string | null;
  techStack: string | null;
  completedLessonsCount: number;
  progressPercent: number;
  createdAt: string;
  updatedAt: string;
}

export interface CourseDetail extends Course {
  lessons: LessonSummary[];
}

export const COURSE_LEVEL_META: Record<
  CourseLevel,
  { label: string; badgeClassName: string }
> = {
  BEGINNER: {
    label: 'Cơ bản',
    badgeClassName: 'bg-[var(--accent-success-soft)] text-[var(--accent-success-text)]',
  },
  INTERMEDIATE: {
    label: 'Trung cấp',
    badgeClassName: 'bg-[var(--accent-info-bg)] text-[var(--accent-info-text)]',
  },
  ADVANCED: {
    label: 'Nâng cao',
    badgeClassName: 'bg-[var(--accent-warning-bg)] text-[var(--accent-warning-text)]',
  },
};

export const COURSE_LEVEL_FILTERS: Array<{ value: CourseLevel | 'ALL'; label: string }> = [
  { value: 'ALL', label: 'Tất cả' },
  { value: 'BEGINNER', label: 'Cơ bản' },
  { value: 'INTERMEDIATE', label: 'Trung cấp' },
  { value: 'ADVANCED', label: 'Nâng cao' },
];

const MODULE_THUMBNAILS: Record<number, string> = {
  0: '/images/cartoon_java_core.jpg',
  1: '/images/cartoon_leaf_pen_logo.jpg',
  2: '/images/cartoon_api_workshop.jpg',
  3: '/images/hero_spring_leaf_pen.jpg',
  4: '/images/cartoon_spring_security.jpg',
  5: '/images/cartoon_leaf_pen_logo.jpg',
  6: '/images/cartoon_career_rocket.jpg',
};

export function getCourseThumbnail(
  moduleOrder: number | null | undefined,
  thumbnailUrl: string | null | undefined,
): string {
  if (thumbnailUrl && thumbnailUrl.trim().length > 0) {
    return thumbnailUrl;
  }
  if (moduleOrder !== null && moduleOrder !== undefined && MODULE_THUMBNAILS[moduleOrder]) {
    return MODULE_THUMBNAILS[moduleOrder];
  }
  return '/images/hero_spring_leaf_pen.jpg';
}

export function parseLearningOutcomes(raw: string | null | undefined): string[] {
  if (!raw) return [];
  return raw
    .split(';')
    .map((item) => item.trim())
    .filter((item) => item.length > 0);
}

export function parseTechStack(raw: string | null | undefined): string[] {
  if (!raw) return [];
  return raw
    .split('·')
    .map((item) => item.trim())
    .filter((item) => item.length > 0);
}
