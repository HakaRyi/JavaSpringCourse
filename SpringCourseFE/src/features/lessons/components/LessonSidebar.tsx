import { Link } from 'react-router-dom';
import { ArrowLeft, Award, CheckCircle2, Circle, ClipboardCheck, Lock, X } from 'lucide-react';
import type { LessonSummary } from '../types';
import { isQuizUnlocked, type QuizSummary } from '../../quizzes/types';

interface LessonSidebarProps {
  courseSlug: string;
  courseModuleOrder: number;
  courseTitle: string;
  currentLessonSlug: string;
  siblingLessons?: LessonSummary[];
  courseQuizzes?: QuizSummary[];
  onCloseMobile: () => void;
}

export function LessonSidebar({
  courseSlug,
  courseModuleOrder,
  courseTitle,
  currentLessonSlug,
  siblingLessons,
  courseQuizzes,
  onCloseMobile,
}: LessonSidebarProps) {
  const courseCompletedCount =
    siblingLessons?.filter((item) => item.completed).length ?? 0;
  const courseTotalCount = siblingLessons?.length ?? 0;
  const coursePercent =
    courseTotalCount > 0
      ? Math.round((courseCompletedCount * 100) / courseTotalCount)
      : 0;
  const moduleExam = courseQuizzes?.find((q) => q.quizType === 'EXAM');

  return (
    <div className="cartoon-border cartoon-shadow rounded-[22px] bg-[var(--bg-surface)] p-4">
      <div className="flex items-start justify-between gap-2">
        <Link
          to={`/courses/${courseSlug}`}
          className="inline-flex items-center gap-1 text-xs font-bold text-[var(--accent-primary)] hover:underline"
        >
          <ArrowLeft className="h-3.5 w-3.5" />
          <span>Quay lại Mô-đun {courseModuleOrder}</span>
        </Link>
        <button
          type="button"
          onClick={onCloseMobile}
          aria-label="Đóng danh sách bài học"
          className="lg:hidden rounded-full p-1 text-[var(--text-muted)] hover:bg-[var(--bg-surface-container)] cursor-pointer"
        >
          <X className="h-4 w-4" />
        </button>
      </div>

      <h2 className="mt-2 font-[var(--font-display)] text-base leading-snug text-[var(--text-heading)]">
        {courseTitle}
      </h2>

      {courseTotalCount > 0 && (
        <div className="mt-3">
          <div className="mb-1 flex items-center justify-between text-[11px] font-bold">
            <span className="text-[var(--text-muted)]">
              {courseCompletedCount}/{courseTotalCount} bài
            </span>
            <span className="text-[var(--accent-primary)]">{coursePercent}%</span>
          </div>
          <div className="h-2 w-full overflow-hidden rounded-full border border-[var(--border-ink)] bg-[var(--bg-surface-low)]">
            <div
              className="h-full rounded-full bg-spring-leaf transition-all duration-300"
              style={{ width: `${coursePercent}%` }}
            />
          </div>
        </div>
      )}

      <nav className="mt-4 space-y-1.5" aria-label="Bài học trong mô-đun">
        {(siblingLessons ?? []).map((item) => {
          const active = item.slug === currentLessonSlug;
          const checkpoints = (courseQuizzes ?? []).filter(
            (q) => q.quizType === 'MINI_QUIZ' && q.afterLessonOrder === item.lessonOrder,
          );
          return (
            <div key={item.id} className="space-y-1">
              <Link
                to={`/lessons/${item.slug}`}
                className={`flex items-start gap-2.5 rounded-xl border-2 px-3 py-2.5 text-xs transition-colors ${
                  active
                    ? 'border-[var(--border-ink)] bg-[var(--accent-secondary-bg)] font-bold text-[var(--accent-secondary-text)]'
                    : 'border-transparent hover:bg-[var(--bg-surface-low)] text-[var(--text-primary)]'
                }`}
              >
                {item.completed ? (
                  <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-[var(--accent-primary)]" />
                ) : (
                  <Circle className="mt-0.5 h-4 w-4 shrink-0 text-[var(--text-muted)]" />
                )}
                <div className="min-w-0 flex-1">
                  <p className="leading-snug">
                    {courseModuleOrder}.{item.lessonOrder} {item.title}
                  </p>
                  <p className="mt-0.5 text-[10px] font-medium text-[var(--text-muted)]">
                    {item.estimatedMinutes} phút
                  </p>
                </div>
              </Link>

              {checkpoints.map((quiz) =>
                isQuizUnlocked(quiz) ? (
                  <Link
                    key={quiz.id}
                    to={`/quizzes/${quiz.slug}`}
                    className="ml-3 flex items-start gap-2 rounded-xl border border-dashed border-[var(--border-ink)]/50 bg-[var(--bg-surface-low)] px-2.5 py-2 text-[11px] font-semibold text-[var(--text-heading)] transition-colors hover:bg-[var(--accent-success-soft)]/50"
                  >
                    {quiz.passed ? (
                      <CheckCircle2 className="mt-0.5 h-3.5 w-3.5 shrink-0 text-[var(--accent-primary)]" />
                    ) : (
                      <ClipboardCheck className="mt-0.5 h-3.5 w-3.5 shrink-0 text-[var(--accent-primary)]" />
                    )}
                    <div className="min-w-0 flex-1">
                      <p className="leading-snug">{quiz.title}</p>
                      <p className="mt-0.5 text-[10px] font-medium text-[var(--text-muted)]">
                        {quiz.questionCount} câu
                        {quiz.bestScorePercent !== null ? ` · Cao nhất ${quiz.bestScorePercent}%` : ''}
                      </p>
                    </div>
                  </Link>
                ) : (
                  <div
                    key={quiz.id}
                    className="ml-3 flex items-start gap-2 rounded-xl border border-dashed border-[var(--border-subtle)] bg-[var(--bg-surface-low)]/70 px-2.5 py-2 text-[11px] font-semibold text-[var(--text-muted)]"
                    title="Hoàn thành các bài học trước checkpoint để mở khóa mini-quiz"
                  >
                    <Lock className="mt-0.5 h-3.5 w-3.5 shrink-0 text-amber-500" />
                    <div className="min-w-0 flex-1">
                      <p className="leading-snug">{quiz.title}</p>
                      <p className="mt-0.5 text-[10px] font-medium text-[var(--text-muted)]">
                        Hoàn thành đến Bài {quiz.afterLessonOrder ?? courseTotalCount} để mở khóa
                      </p>
                    </div>
                  </div>
                ),
              )}
            </div>
          );
        })}

        {moduleExam &&
          (isQuizUnlocked(moduleExam) ? (
            <Link
              to={`/exams/${moduleExam.slug}`}
              className="cartoon-border mt-3 flex items-center gap-2 rounded-xl bg-[var(--bg-band-plum)] px-3 py-2.5 text-xs font-bold text-white transition-transform hover:-translate-y-0.5"
            >
              <Award className="h-4 w-4 shrink-0 text-spring-leaf" />
              <div className="min-w-0 flex-1">
                <p className="leading-snug">Bài kiểm tra Mô-đun</p>
                <p className="text-[10px] font-medium text-[#d4bcf7]">
                  {moduleExam.questionCount} câu
                  {moduleExam.bestScorePercent !== null
                    ? ` · Cao nhất ${moduleExam.bestScorePercent}%`
                    : ` · Đạt ≥ ${moduleExam.passScorePercent}%`}
                </p>
              </div>
            </Link>
          ) : (
            <div
              className="cartoon-border mt-3 flex items-center gap-2 rounded-xl border-dashed bg-[var(--bg-surface-low)] px-3 py-2.5 text-xs font-bold text-[var(--text-muted)]"
              title="Hoàn thành toàn bộ bài học của khóa học để mở khóa bài kiểm tra"
            >
              <Lock className="h-4 w-4 shrink-0 text-amber-500" />
              <div className="min-w-0 flex-1">
                <p className="leading-snug text-[var(--text-heading)]">Bài kiểm tra Mô-đun</p>
                <p className="text-[10px] font-medium text-[var(--text-muted)]">
                  Hoàn thành {moduleExam.courseCompletedLessons}/{moduleExam.courseTotalLessons} bài để mở khóa
                </p>
              </div>
            </div>
          ))}
      </nav>
    </div>
  );
}
