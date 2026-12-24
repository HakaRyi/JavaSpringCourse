import { Link } from 'react-router-dom';
import { ArrowRight, BookOpen, CheckCircle2, Clock } from 'lucide-react';
import {
  COURSE_LEVEL_META,
  getCourseThumbnail,
  parseTechStack,
  type Course,
} from '../types';

interface CourseCardProps {
  course: Course;
}

export function CourseCard({ course }: CourseCardProps) {
  const levelMeta = COURSE_LEVEL_META[course.level];
  const thumbnail = getCourseThumbnail(course.moduleOrder, course.thumbnailUrl);
  const techTags = parseTechStack(course.techStack).slice(0, 3);
  const isCompleted =
    course.lessonsCount > 0 && course.completedLessonsCount >= course.lessonsCount;

  return (
    <article className="cartoon-border cartoon-shadow cartoon-card-interactive group flex flex-col overflow-hidden rounded-[22px] bg-[var(--bg-surface)]">
      <div className="relative h-48 overflow-hidden border-b-2 border-[var(--border-ink)] bg-[var(--bg-surface-container)]">
        <img
          src={thumbnail}
          alt={course.title}
          loading="lazy"
          className="h-full w-full object-cover transition-transform duration-300 group-hover:scale-105"
        />
        <div className="absolute left-3 top-3 flex flex-wrap items-center gap-1.5">
          <span className="inline-flex items-center rounded-full border-2 border-[#241041] bg-[#241041] px-2.5 py-0.5 text-[11px] font-bold text-[#f7edff]">
            Mô-đun {course.moduleOrder}
          </span>
          <span
            className={`inline-flex items-center rounded-full border-2 border-[var(--border-ink)] px-2.5 py-0.5 text-[11px] font-bold ${levelMeta.badgeClassName}`}
          >
            {levelMeta.label}
          </span>
        </div>
        {isCompleted && (
          <span className="absolute right-3 top-3 inline-flex items-center gap-1 rounded-full border-2 border-[#241041] bg-spring-leaf px-2.5 py-0.5 text-[11px] font-bold text-[#181d17]">
            <CheckCircle2 className="h-3.5 w-3.5" />
            Hoàn thành
          </span>
        )}
      </div>

      <div className="flex flex-1 flex-col p-5">
        <h3 className="font-[var(--font-display)] text-xl leading-snug text-[var(--text-heading)] group-hover:text-[var(--accent-primary)] transition-colors">
          {course.title}
        </h3>

        <p className="mt-2 line-clamp-2 text-sm leading-relaxed text-[var(--text-muted)]">
          {course.subtitle}
        </p>

        {techTags.length > 0 && (
          <div className="mt-3.5 flex flex-wrap gap-1.5">
            {techTags.map((tag) => (
              <span
                key={tag}
                className="rounded-full border border-[var(--border-subtle)] bg-[var(--bg-surface-low)] px-2.5 py-0.5 text-[11px] font-semibold text-[var(--text-muted)]"
              >
                {tag}
              </span>
            ))}
          </div>
        )}

        <div className="mt-auto pt-5">
          {/* Progress bar */}
          <div className="mb-3">
            <div className="mb-1 flex items-center justify-between text-xs font-semibold">
              <span className="text-[var(--text-muted)]">
                Tiến độ: {course.completedLessonsCount}/{course.lessonsCount} bài
              </span>
              <span className="text-[var(--accent-primary)]">{course.progressPercent}%</span>
            </div>
            <div className="h-2.5 w-full overflow-hidden rounded-full border-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)]">
              <div
                className="h-full rounded-full bg-spring-leaf transition-all duration-300"
                style={{ width: `${Math.min(100, Math.max(0, course.progressPercent))}%` }}
              />
            </div>
          </div>

          <div className="flex items-center justify-between gap-3 border-t border-[var(--border-subtle)] pt-3.5 text-xs font-semibold text-[var(--text-muted)]">
            <div className="flex items-center gap-3">
              <span className="inline-flex items-center gap-1">
                <Clock className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
                {course.durationHours} giờ
              </span>
              <span className="inline-flex items-center gap-1">
                <BookOpen className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
                {course.lessonsCount} bài
              </span>
            </div>

            <Link
              to={`/courses/${course.slug}`}
              className="cartoon-btn cartoon-border inline-flex items-center gap-1 rounded-full bg-[var(--accent-primary)] px-3.5 py-1.5 text-xs font-bold text-[var(--accent-on-primary)] whitespace-nowrap"
            >
              <span>
                {course.completedLessonsCount > 0 && !isCompleted
                  ? 'Tiếp tục'
                  : isCompleted
                    ? 'Xem lại'
                    : 'Xem chi tiết'}
              </span>
              <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>
        </div>
      </div>
    </article>
  );
}
