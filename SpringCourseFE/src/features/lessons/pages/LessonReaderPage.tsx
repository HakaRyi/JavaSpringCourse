import { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import {
  AlertCircle,
  ArrowLeft,
  ArrowRight,
  BookmarkCheck,
  BookOpen,
  CheckCircle2,
  ChevronRight,
  Circle,
  Clock,
  List,
  Loader2,
  NotebookPen,
  Save,
  Sparkles,
  Target,
  X,
} from 'lucide-react';
import {
  useCourseLessons,
  useLessonDetail,
  useUpdateLessonProgress,
} from '../hooks/useLessons';
import { LessonMarkdown } from '../components/LessonMarkdown';
import { CheckinCard } from '../components/CheckinCard';
import { useAuth } from '../../../lib/auth';

export function LessonReaderPage() {
  const { slug } = useParams();
  const { user } = useAuth();
  const { data: lesson, isLoading, isError } = useLessonDetail(slug);
  const { data: siblingLessons } = useCourseLessons(lesson?.courseSlug);
  const updateProgress = useUpdateLessonProgress(slug);

  const [personalNotes, setPersonalNotes] = useState('');
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [feedback, setFeedback] = useState<{
    type: 'success' | 'error';
    text: string;
  } | null>(null);

  useEffect(() => {
    if (lesson) {
      setPersonalNotes(lesson.progress?.personalNotes ?? '');
      setFeedback(null);
      setSidebarOpen(false);
      window.scrollTo({ top: 0, behavior: 'smooth' });
    }
  }, [lesson?.slug, lesson?.progress?.learnerKey]);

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
    return (
      <div className="mx-auto max-w-[1280px] px-4 py-10 sm:px-6">
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
          <div className="hidden lg:block lg:col-span-3">
            <div className="cartoon-border h-96 rounded-[22px] bg-[var(--bg-surface)] animate-pulse" />
          </div>
          <div className="lg:col-span-9 space-y-5">
            <div className="cartoon-border h-40 rounded-[22px] bg-[var(--bg-surface)] animate-pulse" />
            <div className="cartoon-border h-[480px] rounded-[22px] bg-[var(--bg-surface)] animate-pulse" />
          </div>
        </div>
      </div>
    );
  }

  if (isError || !lesson) {
    return (
      <div className="mx-auto max-w-[760px] px-4 py-16 sm:px-6">
        <div className="cartoon-border cartoon-shadow flex flex-col items-center rounded-[24px] bg-[var(--bg-surface)] p-10 text-center">
          <AlertCircle className="h-12 w-12 text-rose-500" />
          <h1 className="mt-4 font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
            Không tìm thấy bài học
          </h1>
          <p className="mt-2 text-sm text-[var(--text-muted)]">
            Đường dẫn bài học có thể không hợp lệ hoặc máy chủ Backend chưa chạy.
          </p>
          <Link
            to="/courses"
            className="cartoon-btn cartoon-border cartoon-shadow-sm mt-6 inline-flex items-center gap-2 rounded-full bg-[var(--accent-primary)] px-5 py-2.5 text-sm font-bold text-[var(--accent-on-primary)]"
          >
            <ArrowLeft className="h-4 w-4" />
            Về danh sách khóa học
          </Link>
        </div>
      </div>
    );
  }

  const courseCompletedCount =
    siblingLessons?.filter((item) => item.completed).length ?? 0;
  const courseTotalCount = siblingLessons?.length ?? 0;
  const coursePercent =
    courseTotalCount > 0
      ? Math.round((courseCompletedCount * 100) / courseTotalCount)
      : 0;

  const isCompleted = lesson.progress.completed;

  const sidebarContent = (
    <div className="cartoon-border cartoon-shadow rounded-[22px] bg-[var(--bg-surface)] p-4">
      <div className="flex items-start justify-between gap-2">
        <Link
          to={`/courses/${lesson.courseSlug}`}
          className="inline-flex items-center gap-1 text-xs font-bold text-[var(--accent-primary)] hover:underline"
        >
          <ArrowLeft className="h-3.5 w-3.5" />
          <span>Quay lại Mô-đun {lesson.courseModuleOrder}</span>
        </Link>
        <button
          type="button"
          onClick={() => setSidebarOpen(false)}
          aria-label="Đóng danh sách bài học"
          className="lg:hidden rounded-full p-1 text-[var(--text-muted)] hover:bg-[var(--bg-surface-container)] cursor-pointer"
        >
          <X className="h-4 w-4" />
        </button>
      </div>

      <h2 className="mt-2 font-[var(--font-display)] text-base leading-snug text-[var(--text-heading)]">
        {lesson.courseTitle}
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
          const active = item.slug === lesson.slug;
          return (
            <Link
              key={item.id}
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
                  {lesson.courseModuleOrder}.{item.lessonOrder} {item.title}
                </p>
                <p className="mt-0.5 text-[10px] font-medium text-[var(--text-muted)]">
                  {item.estimatedMinutes} phút
                </p>
              </div>
            </Link>
          );
        })}
      </nav>
    </div>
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
        {sidebarOpen && <div className="mb-6 lg:hidden">{sidebarContent}</div>}

        <div className="grid grid-cols-1 gap-8 lg:grid-cols-12">
          {/* Desktop Sidebar */}
          <aside className="hidden lg:block lg:col-span-3">
            <div className="sticky top-24">{sidebarContent}</div>
          </aside>

          {/* Lesson Body */}
          <main className="min-w-0 space-y-8 lg:col-span-9">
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

            {/* Personal Notes & Completion Tracker */}
            <section className="cartoon-border cartoon-shadow rounded-[24px] bg-[var(--bg-surface)] p-6 sm:p-7">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <h2 className="flex items-center gap-2 font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
                  <NotebookPen className="h-6 w-6 text-[var(--accent-primary)]" />
                  Ghi chú cá nhân &amp; Tiến độ học tập
                </h2>
                <span className="rounded-full border border-[var(--border-subtle)] bg-[var(--bg-surface-low)] px-3 py-1 text-xs font-semibold text-[var(--text-muted)]">
                  Học viên:{' '}
                  <strong className="text-[var(--text-heading)]">
                    {user?.fullName ?? user?.email}
                  </strong>
                </span>
              </div>

              <label htmlFor="personal-notes" className="sr-only">
                Ghi chú cá nhân cho bài học
              </label>
              <textarea
                id="personal-notes"
                rows={4}
                maxLength={5000}
                value={personalNotes}
                onChange={(event) => setPersonalNotes(event.target.value)}
                placeholder="Ghi lại điểm bạn thấy tâm đắc, thắc mắc cần tra cứu thêm hoặc đoạn code muốn thử lại..."
                className="cartoon-border mt-4 w-full rounded-2xl bg-[var(--bg-surface-low)] p-4 text-sm leading-relaxed text-[var(--text-primary)] placeholder:text-[var(--text-muted)]/70 focus:outline-none focus:ring-2 focus:ring-spring-leaf"
              />

              <div className="mt-2 flex items-center justify-between text-[11px] font-medium text-[var(--text-muted)]">
                <span>Tối đa 5.000 ký tự — lưu trực tiếp vào cơ sở dữ liệu PostgreSQL</span>
                <span>{personalNotes.length}/5000</span>
              </div>

              {feedback && (
                <div
                  role="status"
                  className={`mt-4 rounded-xl border-2 px-4 py-2.5 text-sm font-semibold ${
                    feedback.type === 'success'
                      ? 'border-[var(--accent-primary)] bg-[var(--accent-success-soft)] text-[var(--accent-success-text)]'
                      : 'border-rose-500 bg-rose-50 text-rose-700'
                  }`}
                >
                  {feedback.text}
                </div>
              )}

              <div className="mt-5 flex flex-wrap items-center justify-between gap-3">
                <button
                  type="button"
                  onClick={handleSaveNotes}
                  disabled={updateProgress.isPending}
                  className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex items-center gap-2 rounded-full bg-[var(--bg-surface-low)] px-5 py-2.5 text-sm font-bold text-[var(--text-heading)] disabled:opacity-60 cursor-pointer"
                >
                  {updateProgress.isPending ? (
                    <Loader2 className="h-4 w-4 animate-spin" />
                  ) : (
                    <Save className="h-4 w-4" />
                  )}
                  <span>Lưu ghi chú</span>
                </button>

                <button
                  type="button"
                  onClick={handleToggleCompleted}
                  disabled={updateProgress.isPending}
                  className={`cartoon-btn cartoon-border cartoon-shadow inline-flex items-center gap-2 rounded-full px-6 py-2.5 text-sm font-bold disabled:opacity-60 cursor-pointer ${
                    isCompleted
                      ? 'bg-[var(--accent-secondary-bg)] text-[var(--accent-secondary-text)]'
                      : 'bg-[var(--accent-primary)] text-[var(--accent-on-primary)]'
                  }`}
                >
                  {updateProgress.isPending ? (
                    <Loader2 className="h-4 w-4 animate-spin" />
                  ) : (
                    <CheckCircle2 className="h-4 w-4" />
                  )}
                  <span>
                    {isCompleted ? 'Đã hoàn thành ✓ (Bấm để hủy)' : 'Đánh dấu hoàn thành'}
                  </span>
                </button>
              </div>
            </section>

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

              {lesson.nextLessonSlug ? (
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
