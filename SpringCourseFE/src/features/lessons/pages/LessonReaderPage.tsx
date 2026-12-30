import { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import {
  ArrowLeft,
  ArrowRight,
  BookmarkCheck,
  BookOpen,
  CheckCircle2,
  ChevronRight,
  ClipboardCheck,
  Clock,
  List,
  Lock,
  Sparkles,
  Target,
} from 'lucide-react';
import {
  useCourseLessons,
  useLessonDetail,
  useUpdateLessonProgress,
} from '../hooks/useLessons';
import { useCourseQuizzes } from '../../quizzes/hooks/useQuizzes';
import { isQuizUnlocked } from '../../quizzes/types';
import { LessonMarkdown } from '../components/LessonMarkdown';
import { CheckinCard } from '../components/CheckinCard';
import {
  LessonNotesPanel,
  type NotesFeedback,
} from '../components/LessonNotesPanel';
import {
  LessonNotFoundState,
  LessonReaderSkeleton,
} from '../components/LessonReaderStates';
import { LessonSidebar } from '../components/LessonSidebar';
import { useAuth } from '../../../lib/auth';

export function LessonReaderPage() {
  const { slug } = useParams();
  const { user } = useAuth();
  const { data: lesson, isLoading, isError } = useLessonDetail(slug);
  const { data: siblingLessons } = useCourseLessons(lesson?.courseSlug);
  const { data: courseQuizzes } = useCourseQuizzes(lesson?.courseSlug);
  const updateProgress = useUpdateLessonProgress(slug);

  const [personalNotes, setPersonalNotes] = useState('');
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [feedback, setFeedback] = useState<NotesFeedback | null>(null);

  useEffect(() => {
    if (lesson) {
      setPersonalNotes(lesson.progress?.personalNotes ?? '');
      setFeedback(null);
      setSidebarOpen(false);
      window.scrollTo({ top: 0, behavior: 'smooth' });
    }
  }, [lesson?.slug, lesson?.progress?.learnerKey]);

  useEffect(() => {
    const syncedNotes = lesson?.progress?.personalNotes;
    if (syncedNotes !== undefined) {
      setPersonalNotes(syncedNotes ?? '');
    }
  }, [lesson?.progress?.personalNotes]);

  const handleSaveNotes = () => {
    if (!lesson) return;
    setFeedback(null);
    updateProgress.mutate(
      {
        completed: lesson.progress.completed,
        personalNotes,
      },
      {
        onSuccess: () => {
          setFeedback({
            type: 'success',
            text: `Đã lưu ghi chú cá nhân cho tài khoản "${user?.fullName ?? ''}".`,
          });
        },
        onError: () => {
          setFeedback({
            type: 'error',
            text: 'Không thể lưu ghi chú. Vui lòng kiểm tra kết nối Backend.',
          });
        },
      },
    );
  };

  const handleToggleCompleted = () => {
    if (!lesson) return;
    const nextCompleted = !lesson.progress.completed;
    setFeedback(null);
    updateProgress.mutate(
      {
        completed: nextCompleted,
        personalNotes,
      },
      {
        onSuccess: () => {
          setFeedback({
            type: 'success',
            text: nextCompleted
              ? 'Đã đánh dấu hoàn thành bài học! Tiếp tục bài kế tiếp nhé.'
              : 'Đã chuyển bài học về trạng thái chưa hoàn thành.',
          });
        },
        onError: () => {
          setFeedback({
            type: 'error',
            text: 'Không thể cập nhật tiến độ. Vui lòng thử lại.',
          });
        },
      },
    );
  };

  if (isLoading) {
    return <LessonReaderSkeleton />;
  }

  if (isError || !lesson) {
    return <LessonNotFoundState />;
  }

  const isCompleted = lesson.progress.completed;
  const checkpointQuiz = (courseQuizzes ?? []).find(
    (q) => q.quizType === 'MINI_QUIZ' && q.afterLessonOrder === lesson.lessonOrder,
  );

  const sidebar = (
    <LessonSidebar
      courseSlug={lesson.courseSlug}
      courseModuleOrder={lesson.courseModuleOrder}
      courseTitle={lesson.courseTitle}
      currentLessonSlug={lesson.slug}
      siblingLessons={siblingLessons}
      courseQuizzes={courseQuizzes}
      onCloseMobile={() => setSidebarOpen(false)}
    />
  );

  return (
    <div className="bg-leaf-grid pb-16">
      {/* Top Lesson Context Bar */}
      <div className="border-b-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)]">
        <div className="mx-auto flex max-w-[1280px] flex-wrap items-center justify-between gap-3 px-4 py-3 sm:px-6">
          <div className="flex flex-wrap items-center gap-1.5 text-xs font-semibold text-[var(--text-muted)]">
            <Link to="/courses" className="hover:text-[var(--accent-primary)]">
              Khóa học
            </Link>
            <ChevronRight className="h-3.5 w-3.5" />
            <Link
              to={`/courses/${lesson.courseSlug}`}
              className="hover:text-[var(--accent-primary)]"
            >
              Mô-đun {lesson.courseModuleOrder}
            </Link>
            <ChevronRight className="h-3.5 w-3.5" />
            <span className="text-[var(--text-heading)]">Bài {lesson.lessonOrder}</span>
          </div>

          <div className="flex items-center gap-2">
            <span className="inline-flex items-center gap-1 rounded-full border border-[var(--border-subtle)] bg-[var(--bg-surface)] px-2.5 py-1 text-xs font-semibold text-[var(--text-muted)]">
              <Clock className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
              {lesson.estimatedMinutes} phút
            </span>
            {isCompleted && (
              <span className="cartoon-border inline-flex items-center gap-1 rounded-full bg-[var(--accent-success-soft)] px-2.5 py-1 text-xs font-bold text-[var(--accent-success-text)]">
                <CheckCircle2 className="h-3.5 w-3.5" />
                Đã hoàn thành
              </span>
            )}
            <button
              type="button"
              onClick={() => setSidebarOpen((prev) => !prev)}
              className="cartoon-border inline-flex lg:hidden items-center gap-1.5 rounded-full bg-[var(--bg-surface)] px-3 py-1 text-xs font-bold text-[var(--text-heading)] cursor-pointer"
            >
              <List className="h-3.5 w-3.5" />
              <span>Mục lục</span>
            </button>
          </div>
        </div>
      </div>

      {/* Main Reader Grid */}
      <div className="mx-auto mt-7 max-w-[1280px] px-4 sm:px-6">
        {sidebarOpen && <div className="mb-6 lg:hidden">{sidebar}</div>}

        <div className="grid grid-cols-1 gap-8 lg:grid-cols-12">
          {/* Desktop Sidebar (right side so AI chat overlays sidebar instead of lesson content) */}
          <aside className="hidden lg:order-2 lg:block lg:col-span-3">
            <div className="sticky top-24">{sidebar}</div>
          </aside>

          {/* Lesson Body */}
          <main className="min-w-0 space-y-8 lg:order-1 lg:col-span-9">
            {/* Lesson Header Card */}
            <header className="cartoon-border cartoon-shadow rounded-[24px] bg-[var(--bg-surface)] p-6 sm:p-8">
              <div className="flex flex-wrap items-center gap-2">
                <span className="inline-flex items-center rounded-full border-2 border-[#241041] bg-[#241041] px-3 py-0.5 text-xs font-bold text-[#f7edff]">
                  Mô-đun {lesson.courseModuleOrder} · Bài {lesson.lessonOrder}
                </span>
                <span className="cartoon-border inline-flex items-center gap-1 rounded-full bg-[var(--accent-secondary-bg)] px-3 py-0.5 text-xs font-bold text-[var(--accent-secondary-text)]">
                  <Sparkles className="h-3 w-3" />
                  Problem-Driven Teaching
                </span>
              </div>

              <h1 className="mt-4 font-[var(--font-display)] text-3xl leading-tight text-[var(--text-heading)] sm:text-4xl">
                {lesson.title}
              </h1>
              <p className="mt-3 text-base leading-relaxed text-[var(--text-muted)]">
                {lesson.summary}
              </p>

              <div className="mt-6 grid grid-cols-1 gap-4 md:grid-cols-2">
                <div className="rounded-2xl border-2 border-[var(--border-ink)] bg-[var(--accent-success-soft)]/50 p-4">
                  <p className="flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-[var(--accent-success-text)]">
                    <Target className="h-4 w-4" />
                    Mục tiêu bài học
                  </p>
                  <p className="mt-2 text-sm leading-relaxed text-[var(--text-primary)]">
                    {lesson.teachingGoal}
                  </p>
                </div>

                <div className="rounded-2xl border-2 border-[var(--border-ink)] bg-[var(--accent-warning-bg)]/50 p-4">
                  <p className="flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-[var(--accent-warning-text)]">
                    <BookOpen className="h-4 w-4" />
                    Vấn đề cần giải quyết
                  </p>
                  <p className="mt-2 text-sm leading-relaxed text-[var(--text-primary)]">
                    {lesson.problemStatement}
                  </p>
                </div>
              </div>
            </header>

            {/* 8-Section Markdown Content */}
            <article className="cartoon-border cartoon-shadow rounded-[24px] bg-[var(--bg-surface)] p-6 sm:p-8">
              <LessonMarkdown content={lesson.contentMarkdown} />
            </article>

            {/* Key Takeaways */}
            {lesson.keyTakeaways.length > 0 && (
              <section className="cartoon-border cartoon-shadow-green rounded-[24px] bg-[var(--bg-band-plum)] p-6 text-[#f7edff] sm:p-7">
                <h2 className="flex items-center gap-2 font-[var(--font-display)] text-2xl text-white">
                  <BookmarkCheck className="h-6 w-6 text-spring-leaf" />
                  Điểm cốt lõi cần nhớ
                </h2>
                <ul className="mt-4 grid grid-cols-1 gap-3 sm:grid-cols-2">
                  {lesson.keyTakeaways.map((point, index) => (
                    <li
                      key={index}
                      className="flex items-start gap-2.5 rounded-2xl border border-[#f7edff]/20 bg-[#321b56] p-3.5 text-sm leading-relaxed"
                    >
                      <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-spring-leaf" />
                      <span>{point}</span>
                    </li>
                  ))}
                </ul>
              </section>
            )}

            {/* Check-in Interactive Questions */}
            {lesson.checkins.length > 0 && (
              <section className="space-y-4">
                <div>
                  <h2 className="font-[var(--font-display)] text-2xl text-[var(--text-heading)] sm:text-3xl">
                    Kiểm chứng tư duy (Check-in)
                  </h2>
                  <p className="mt-1 text-sm text-[var(--text-muted)]">
                    Hãy tự trả lời trong đầu trước khi bấm mở Gợi ý hoặc Đáp án để nhớ
                    sâu hơn.
                  </p>
                </div>
                <div className="space-y-4">
                  {lesson.checkins.map((checkin) => (
                    <CheckinCard key={checkin.id} checkin={checkin} />
                  ))}
                </div>
              </section>
            )}

            <LessonNotesPanel
              personalNotes={personalNotes}
              onNotesChange={setPersonalNotes}
              userLabel={user?.fullName ?? user?.email ?? ''}
              isCompleted={isCompleted}
              isPending={updateProgress.isPending}
              feedback={feedback}
              onSaveNotes={handleSaveNotes}
              onToggleCompleted={handleToggleCompleted}
            />

            {/* Mini-Quiz Checkpoint Callout */}
            {checkpointQuiz && (
              <section className="cartoon-border cartoon-shadow rounded-[24px] bg-[var(--accent-secondary-bg)] p-6">
                <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
                  <div className="space-y-1.5">
                    <span className="inline-flex items-center gap-1.5 rounded-full border-2 border-[#241041] bg-[#241041] px-2.5 py-0.5 text-[11px] font-bold text-[#f7edff]">
                      {isQuizUnlocked(checkpointQuiz) ? (
                        <ClipboardCheck className="h-3.5 w-3.5 text-spring-leaf" />
                      ) : (
                        <Lock className="h-3.5 w-3.5 text-amber-400" />
                      )}
                      Checkpoint ôn tập cụm bài
                    </span>
                    <h2 className="font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
                      {checkpointQuiz.title}
                    </h2>
                    <p className="text-sm text-[var(--text-primary)]">
                      {checkpointQuiz.description} ({checkpointQuiz.questionCount} câu ·
                      phản hồi ngay sau từng câu).
                    </p>
                  </div>
                  {isQuizUnlocked(checkpointQuiz) ? (
                    <Link
                      to={`/quizzes/${checkpointQuiz.slug}`}
                      className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex shrink-0 items-center justify-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-3 text-sm font-bold text-[var(--accent-on-primary)]"
                    >
                      <span>
                        {checkpointQuiz.passed ? 'Làm lại Mini-quiz' : 'Làm Mini-quiz ngay'}
                      </span>
                      <ArrowRight className="h-4 w-4" />
                    </Link>
                  ) : (
                    <span className="cartoon-border inline-flex shrink-0 items-center justify-center gap-2 rounded-full bg-[var(--bg-surface)] px-5 py-3 text-xs font-bold text-[var(--text-muted)]">
                      <Lock className="h-4 w-4 text-amber-500" />
                      <span>
                        Hoàn thành Bài 1 → {checkpointQuiz.afterLessonOrder ?? lesson.lessonOrder} để mở khóa
                      </span>
                    </span>
                  )}
                </div>
              </section>
            )}

            {/* Previous / Next Navigation */}
            <nav
              aria-label="Điều hướng bài học"
              className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between"
            >
              {lesson.previousLessonSlug ? (
                <Link
                  to={`/lessons/${lesson.previousLessonSlug}`}
                  className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex items-center justify-center gap-2 rounded-full bg-[var(--bg-surface)] px-5 py-3 text-sm font-bold text-[var(--text-heading)]"
                >
                  <ArrowLeft className="h-4 w-4" />
                  <span>Bài trước</span>
                </Link>
              ) : (
                <span />
              )}

              {checkpointQuiz ? (
                isQuizUnlocked(checkpointQuiz) ? (
                  <div className="flex flex-col items-center gap-2 sm:items-end">
                    <Link
                      to={`/quizzes/${checkpointQuiz.slug}`}
                      className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center justify-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-3 text-sm font-bold text-[var(--accent-on-primary)]"
                    >
                      <ClipboardCheck className="h-4 w-4" />
                      <span>Làm Mini-quiz ôn tập</span>
                      <ArrowRight className="h-4 w-4" />
                    </Link>
                    {lesson.nextLessonSlug && (
                      <Link
                        to={`/lessons/${lesson.nextLessonSlug}`}
                        className="text-xs font-semibold text-[var(--text-muted)] hover:text-[var(--accent-primary)] hover:underline"
                      >
                        Bỏ qua, sang bài tiếp theo →
                      </Link>
                    )}
                  </div>
                ) : lesson.nextLessonSlug ? (
                  <div className="flex flex-col items-center gap-1.5 sm:items-end">
                    <Link
                      to={`/lessons/${lesson.nextLessonSlug}`}
                      className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center justify-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-3 text-sm font-bold text-[var(--accent-on-primary)]"
                    >
                      <span>Bài tiếp theo</span>
                      <ArrowRight className="h-4 w-4" />
                    </Link>
                    <span className="inline-flex items-center gap-1 text-xs font-semibold text-[var(--text-muted)]">
                      <Lock className="h-3 w-3 text-amber-500" />
                      Mini-quiz mở sau khi hoàn thành Bài 1 → {checkpointQuiz.afterLessonOrder ?? lesson.lessonOrder}
                    </span>
                  </div>
                ) : (
                  <div className="flex flex-col items-center gap-1.5 sm:items-end">
                    <Link
                      to={`/courses/${lesson.courseSlug}`}
                      className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center justify-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-3 text-sm font-bold text-[var(--accent-on-primary)]"
                    >
                      <span>Quay lại khóa học</span>
                      <ArrowRight className="h-4 w-4" />
                    </Link>
                    <span className="inline-flex items-center gap-1 text-xs font-semibold text-[var(--text-muted)]">
                      <Lock className="h-3 w-3 text-amber-500" />
                      Mini-quiz mở sau khi hoàn thành Bài 1 → {checkpointQuiz.afterLessonOrder ?? lesson.lessonOrder}
                    </span>
                  </div>
                )
              ) : lesson.nextLessonSlug ? (
                <Link
                  to={`/lessons/${lesson.nextLessonSlug}`}
                  className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center justify-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-3 text-sm font-bold text-[var(--accent-on-primary)]"
                >
                  <span>Bài tiếp theo</span>
                  <ArrowRight className="h-4 w-4" />
                </Link>
              ) : (
                <Link
                  to="/courses"
                  className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center justify-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-3 text-sm font-bold text-[var(--accent-on-primary)]"
                >
                  <span>Hoàn tất lộ trình — Xem tất cả khóa học</span>
                  <ArrowRight className="h-4 w-4" />
                </Link>
              )}
            </nav>
          </main>
        </div>
      </div>
    </div>
  );
}
