import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  AlertCircle,
  ArrowRight,
  Award,
  CheckCircle2,
  ClipboardCheck,
  Clock,
  Layers,
  Lock,
  Search,
  Sparkles,
  Target,
  Trophy,
  X,
} from 'lucide-react';
import { useExams } from '../hooks/useQuizzes';
import { isQuizUnlocked, type QuizSummary } from '../types';
import { COURSE_LEVEL_META } from '../../courses/types';
import { useAuth } from '../../../lib/auth';

type TrackFilter = 'ALL' | 'SPRING' | 'AI';

function ExamCard({ exam }: { exam: QuizSummary }) {
  const levelMeta = COURSE_LEVEL_META[exam.courseLevel];
  const hasAttempts = exam.attemptsCount > 0;
  const unlocked = isQuizUnlocked(exam);
  const totalLessons = exam.courseTotalLessons ?? 0;
  const completedLessons = exam.courseCompletedLessons ?? 0;
  const courseProgressPercent =
    totalLessons > 0 ? Math.round((completedLessons * 100) / totalLessons) : 0;

  return (
    <article
      className={`cartoon-border cartoon-card-interactive flex h-full flex-col rounded-[22px] p-5 ${
        exam.passed
          ? 'bg-[var(--accent-success-soft)]/35'
          : !unlocked
            ? 'bg-[var(--bg-surface)]/85'
            : 'bg-[var(--bg-surface)]'
      }`}
    >
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex flex-wrap items-center gap-1.5">
          <span className="inline-flex items-center rounded-full border-2 border-[#241041] bg-[#241041] px-2.5 py-0.5 text-[11px] font-bold text-[#f7edff]">
            Mô-đun {exam.courseModuleOrder}
          </span>
          <span
            className={`cartoon-border inline-flex items-center rounded-full px-2.5 py-0.5 text-[11px] font-bold ${levelMeta.badgeClassName}`}
          >
            {levelMeta.label}
          </span>
        </div>

        {exam.passed ? (
          <span className="cartoon-border inline-flex items-center gap-1 rounded-full bg-[var(--accent-success-soft)] px-2.5 py-0.5 text-[11px] font-bold text-[var(--accent-success-text)]">
            <CheckCircle2 className="h-3.5 w-3.5" />
            Đã đạt
          </span>
        ) : !unlocked ? (
          <span className="cartoon-border inline-flex items-center gap-1 rounded-full bg-[var(--bg-surface-low)] px-2.5 py-0.5 text-[11px] font-bold text-[var(--text-muted)]">
            <Lock className="h-3.5 w-3.5 text-amber-500" />
            Chưa mở khóa
          </span>
        ) : hasAttempts ? (
          <span className="cartoon-border inline-flex items-center gap-1 rounded-full bg-[var(--accent-warning-bg)] px-2.5 py-0.5 text-[11px] font-bold text-[var(--accent-warning-text)]">
            Chưa đạt
          </span>
        ) : null}
      </div>

      <h3 className="mt-3.5 font-[var(--font-display)] text-xl leading-snug text-[var(--text-heading)]">
        {exam.title}
      </h3>
      <p className="mt-2 flex-1 text-sm leading-relaxed text-[var(--text-muted)]">
        {exam.description}
      </p>

      {/* Linked course progress */}
      {totalLessons > 0 && (
        <div className="mt-3 rounded-xl border border-[var(--border-subtle)] bg-[var(--bg-surface-low)] px-3 py-2.5">
          <div className="flex items-center justify-between gap-2 text-[11px] font-bold">
            <span className="truncate text-[var(--text-muted)]">
              Khóa học: {exam.courseTitle}
            </span>
            <span
              className={`shrink-0 ${
                exam.courseCompleted ? 'text-[var(--accent-primary)]' : 'text-[var(--text-heading)]'
              }`}
            >
              {completedLessons}/{totalLessons} bài
            </span>
          </div>
          <div className="mt-1.5 h-2 w-full overflow-hidden rounded-full border border-[var(--border-ink)] bg-[var(--bg-surface)]">
            <div
              className={`h-full rounded-full transition-all duration-300 ${
                exam.courseCompleted ? 'bg-spring-leaf' : 'bg-amber-400'
              }`}
              style={{ width: `${courseProgressPercent}%` }}
            />
          </div>
        </div>
      )}

      <div className="mt-4 flex flex-wrap items-center gap-x-4 gap-y-2 border-t border-dashed border-[var(--border-subtle)] pt-3.5 text-xs font-semibold text-[var(--text-primary)]">
        <span className="inline-flex items-center gap-1">
          <ClipboardCheck className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
          {exam.questionCount} câu hỏi
        </span>
        {exam.timeLimitMinutes && (
          <span className="inline-flex items-center gap-1">
            <Clock className="h-3.5 w-3.5 text-amber-500" />
            {exam.timeLimitMinutes} phút
          </span>
        )}
        <span className="inline-flex items-center gap-1">
          <Target className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
          Đạt ≥ {exam.passScorePercent}%
        </span>
      </div>

      {hasAttempts && exam.bestScorePercent !== null && (
        <div className="mt-3 flex items-center justify-between rounded-xl border border-[var(--border-subtle)] bg-[var(--bg-surface-low)] px-3 py-2 text-xs">
          <span className="font-semibold text-[var(--text-muted)]">
            Điểm cao nhất ({exam.attemptsCount} lần làm)
          </span>
          <span
            className={`font-[var(--font-display)] text-base ${
              exam.passed ? 'text-[var(--accent-primary)]' : 'text-amber-600'
            }`}
          >
            {exam.bestScorePercent}%
          </span>
        </div>
      )}

      <div className="mt-4 flex items-center gap-2">
        {unlocked ? (
          <>
            <Link
              to={`/exams/${exam.slug}`}
              className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex flex-1 items-center justify-center gap-1.5 rounded-full bg-[var(--accent-primary)] px-4 py-2.5 text-xs font-bold text-[var(--accent-on-primary)]"
            >
              <span>{hasAttempts ? 'Làm lại bài kiểm tra' : 'Bắt đầu làm bài'}</span>
              <ArrowRight className="h-3.5 w-3.5" />
            </Link>
            <Link
              to={`/courses/${exam.courseSlug}`}
              className="cartoon-btn cartoon-border inline-flex items-center justify-center rounded-full bg-[var(--bg-surface-low)] px-3 py-2.5 text-xs font-bold text-[var(--text-heading)]"
              title="Xem khóa học liên quan"
            >
              Ôn bài
            </Link>
          </>
        ) : (
          <>
            <Link
              to={`/courses/${exam.courseSlug}`}
              className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex flex-1 items-center justify-center gap-1.5 rounded-full bg-[var(--bg-surface-low)] px-4 py-2.5 text-xs font-bold text-[var(--text-heading)] hover:bg-[var(--bg-surface-container)]"
            >
              <span>
                {completedLessons > 0
                  ? 'Tiếp tục học để mở khóa'
                  : 'Học khóa học để mở khóa'}
              </span>
              <ArrowRight className="h-3.5 w-3.5" />
            </Link>
            <span
              className="cartoon-border inline-flex items-center justify-center rounded-full bg-[var(--bg-surface-low)] px-3 py-2.5 text-xs font-bold text-[var(--text-muted)]"
              title="Hoàn thành toàn bộ bài học của khóa học để mở khóa bài kiểm tra"
            >
              <Lock className="h-3.5 w-3.5" />
            </span>
          </>
        )}
      </div>
    </article>
  );
}

export function ExamsPage() {
  const { isAuthenticated } = useAuth();
  const { data: exams, isLoading, isError, refetch } = useExams();
  const [trackFilter, setTrackFilter] = useState<TrackFilter>('ALL');
  const [searchQuery, setSearchQuery] = useState('');

  const filteredExams = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    return (exams ?? []).filter((exam) => {
      if (trackFilter === 'SPRING' && exam.courseModuleOrder > 6) return false;
      if (trackFilter === 'AI' && exam.courseModuleOrder <= 6) return false;
      if (!q) return true;
      return (
        exam.title.toLowerCase().includes(q) ||
        exam.description.toLowerCase().includes(q) ||
        exam.courseTitle.toLowerCase().includes(q)
      );
    });
  }, [exams, trackFilter, searchQuery]);

  const springExams = useMemo(
    () => filteredExams.filter((e) => e.courseModuleOrder <= 6),
    [filteredExams],
  );
  const aiExams = useMemo(
    () => filteredExams.filter((e) => e.courseModuleOrder > 6),
    [filteredExams],
  );

  const stats = useMemo(() => {
    const list = exams ?? [];
    const total = list.length;
    const passed = list.filter((e) => e.passed).length;
    const totalQuestions = list.reduce((sum, e) => sum + e.questionCount, 0);
    const percent = total > 0 ? Math.round((passed * 100) / total) : 0;
    return { total, passed, totalQuestions, percent };
  }, [exams]);

  return (
    <div className="bg-leaf-grid pb-16">
      <div className="mx-auto max-w-[1200px] px-4 py-10 sm:px-6 sm:py-12">
        {/* Header */}
        <section className="grid grid-cols-1 items-center gap-6 lg:grid-cols-12">
          <div className="lg:col-span-7">
            <span className="cartoon-border inline-flex items-center gap-1.5 rounded-full bg-[var(--accent-secondary-bg)] px-3.5 py-1 text-xs font-bold text-[var(--accent-secondary-text)]">
              <Award className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
              Ngân hàng đề kiểm tra ôn tập
            </span>
            <h1 className="mt-4 font-[var(--font-display)] text-3xl leading-tight text-[var(--text-heading)] sm:text-5xl">
              Bài kiểm tra tổng hợp theo Mô-đun
            </h1>
            <p className="mt-3 text-base leading-relaxed text-[var(--text-muted)]">
              Mỗi bài kiểm tra gắn liền với một khóa học mô-đun và gồm ít nhất 10 câu hỏi
              trắc nghiệm thực tế. Hãy hoàn thành <strong>100% bài học</strong> của khóa học
              liên kết để mở khóa bài kiểm tra tương ứng.
            </p>
            {!isAuthenticated && (
              <p className="mt-3 inline-flex items-center gap-1.5 rounded-full border border-[var(--border-subtle)] bg-[var(--bg-surface)] px-3 py-1.5 text-xs font-semibold text-[var(--text-muted)]">
                <Lock className="h-3.5 w-3.5 text-amber-500" />
                Bạn có thể xem danh sách đề tự do; cần{' '}
                <Link to="/auth" className="font-bold text-[var(--accent-primary)] hover:underline">
                  đăng nhập
                </Link>{' '}
                khi bắt đầu làm bài để lưu điểm.
              </p>
            )}
          </div>

          <div className="lg:col-span-5">
            <div className="cartoon-border cartoon-shadow-green rounded-[24px] bg-[var(--bg-band-plum)] p-6 text-white">
              <div className="flex items-center gap-2">
                <Trophy className="h-5 w-5 text-spring-leaf" />
                <h2 className="font-[var(--font-display)] text-xl">Tiến độ ôn tập</h2>
              </div>
              <div className="mt-4 grid grid-cols-3 gap-3 text-center">
                <div className="rounded-2xl border border-white/15 bg-[#321b56] p-3">
                  <p className="font-[var(--font-display)] text-2xl text-white">
                    {stats.total}
                  </p>
                  <p className="mt-0.5 text-[11px] font-semibold text-[#d4bcf7]">
                    Bài kiểm tra
                  </p>
                </div>
                <div className="rounded-2xl border border-white/15 bg-[#321b56] p-3">
                  <p className="font-[var(--font-display)] text-2xl text-spring-leaf">
                    {stats.passed}/{stats.total}
                  </p>
                  <p className="mt-0.5 text-[11px] font-semibold text-[#d4bcf7]">
                    Đã đạt (≥70%)
                  </p>
                </div>
                <div className="rounded-2xl border border-white/15 bg-[#321b56] p-3">
                  <p className="font-[var(--font-display)] text-2xl text-white">
                    {stats.totalQuestions}
                  </p>
                  <p className="mt-0.5 text-[11px] font-semibold text-[#d4bcf7]">
                    Câu hỏi
                  </p>
                </div>
              </div>
              <div className="mt-4">
                <div className="mb-1 flex items-center justify-between text-xs font-bold">
                  <span className="text-[#d4bcf7]">Mức độ hoàn thành</span>
                  <span className="text-spring-leaf">{stats.percent}%</span>
                </div>
                <div className="h-2.5 w-full overflow-hidden rounded-full border border-[#f7edff]/40 bg-[#150b26]">
                  <div
                    className="h-full rounded-full bg-spring-leaf transition-all duration-300"
                    style={{ width: `${stats.percent}%` }}
                  />
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* Filters */}
        <section className="mt-8 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex flex-wrap gap-2">
            {(
              [
                { id: 'ALL', label: 'Tất cả' },
                { id: 'SPRING', label: 'Java & Spring Boot (Mô-đun 0–6)' },
                { id: 'AI', label: 'AI Engineering (Mô-đun 7–10)' },
              ] as const
            ).map((tab) => (
              <button
                key={tab.id}
                type="button"
                onClick={() => setTrackFilter(tab.id)}
                className={`cartoon-btn cartoon-border rounded-full px-4 py-2 text-xs font-bold cursor-pointer ${
                  trackFilter === tab.id
                    ? 'bg-[var(--accent-primary)] text-[var(--accent-on-primary)] cartoon-shadow-sm'
                    : 'bg-[var(--bg-surface)] text-[var(--text-heading)]'
                }`}
              >
                {tab.label}
              </button>
            ))}
          </div>

          <div className="relative w-full sm:w-72">
            <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[var(--text-muted)]" />
            <input
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Tìm bài kiểm tra..."
              className="cartoon-border h-10 w-full rounded-full bg-[var(--bg-surface)] pl-10 pr-9 text-xs font-semibold text-[var(--text-heading)] placeholder:text-[var(--text-muted)] focus:outline-none focus:ring-2 focus:ring-[var(--accent-primary)]"
            />
            {searchQuery && (
              <button
                type="button"
                onClick={() => setSearchQuery('')}
                aria-label="Xóa tìm kiếm"
                className="absolute right-3 top-1/2 -translate-y-1/2 text-[var(--text-muted)] hover:text-[var(--text-heading)] cursor-pointer"
              >
                <X className="h-4 w-4" />
              </button>
            )}
          </div>
        </section>

        {/* States */}
        {isLoading && (
          <div className="mt-8 grid grid-cols-1 gap-5 md:grid-cols-2 lg:grid-cols-3">
            {Array.from({ length: 6 }).map((_, idx) => (
              <div
                key={idx}
                className="cartoon-border h-64 rounded-[22px] bg-[var(--bg-surface)] animate-pulse"
              />
            ))}
          </div>
        )}

        {isError && (
          <div className="cartoon-border cartoon-shadow mt-8 flex flex-col items-center rounded-[24px] bg-[var(--bg-surface)] p-10 text-center">
            <AlertCircle className="h-10 w-10 text-rose-500" />
            <h2 className="mt-3 font-[var(--font-display)] text-xl text-[var(--text-heading)]">
              Không thể tải danh sách bài kiểm tra
            </h2>
            <p className="mt-1 text-sm text-[var(--text-muted)]">
              Vui lòng kiểm tra kết nối Backend và thử lại.
            </p>
            <button
              type="button"
              onClick={() => refetch()}
              className="cartoon-btn cartoon-border cartoon-shadow-sm mt-5 rounded-full bg-[var(--accent-primary)] px-5 py-2 text-xs font-bold text-[var(--accent-on-primary)] cursor-pointer"
            >
              Thử lại
            </button>
          </div>
        )}

        {!isLoading && !isError && filteredExams.length === 0 && (
          <div className="cartoon-border mt-8 rounded-[24px] bg-[var(--bg-surface)] p-10 text-center">
            <p className="font-[var(--font-display)] text-xl text-[var(--text-heading)]">
              Không tìm thấy bài kiểm tra phù hợp
            </p>
            <p className="mt-1 text-sm text-[var(--text-muted)]">
              Hãy thử đổi từ khóa tìm kiếm hoặc chọn nhóm lộ trình khác.
            </p>
          </div>
        )}

        {/* Spring Boot Track Group */}
        {springExams.length > 0 && (
          <section className="mt-10">
            <div className="mb-4 flex items-center gap-2">
              <Layers className="h-5 w-5 text-[var(--accent-primary)]" />
              <h2 className="font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
                Lộ trình Java Core &amp; Spring Boot 4.2
              </h2>
              <span className="rounded-full border border-[var(--border-subtle)] bg-[var(--bg-surface)] px-2.5 py-0.5 text-xs font-bold text-[var(--text-muted)]">
                {springExams.length} đề
              </span>
            </div>
            <div className="grid grid-cols-1 gap-5 md:grid-cols-2 lg:grid-cols-3">
              {springExams.map((exam) => (
                <ExamCard key={exam.id} exam={exam} />
              ))}
            </div>
          </section>
        )}

        {/* AI Engineering Track Group */}
        {aiExams.length > 0 && (
          <section className="mt-12">
            <div className="mb-4 flex items-center gap-2">
              <Sparkles className="h-5 w-5 text-[var(--accent-primary)]" />
              <h2 className="font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
                Lộ trình AI Engineering Thực Chiến
              </h2>
              <span className="rounded-full border border-[var(--border-subtle)] bg-[var(--bg-surface)] px-2.5 py-0.5 text-xs font-bold text-[var(--text-muted)]">
                {aiExams.length} đề
              </span>
            </div>
            <div className="grid grid-cols-1 gap-5 md:grid-cols-2 lg:grid-cols-3">
              {aiExams.map((exam) => (
                <ExamCard key={exam.id} exam={exam} />
              ))}
            </div>
          </section>
        )}
      </div>
    </div>
  );
}
