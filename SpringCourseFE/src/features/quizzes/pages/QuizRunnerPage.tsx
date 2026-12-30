import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import axios from 'axios';
import {
  AlertCircle,
  ArrowLeft,
  ArrowRight,
  Award,
  BookOpen,
  CheckCircle2,
  ChevronRight,
  Clock,
  Filter,
  History,
  Lock,
  Play,
  RotateCcw,
  Shuffle,
  Target,
  Timer,
  XCircle,
} from 'lucide-react';
import { extractApiError } from '../../../lib/api';
import {
  useCourseQuizzes,
  useQuizAttemptDetail,
  useQuizDetail,
  useSubmitQuizAttempt,
} from '../hooks/useQuizzes';
import { useCourseLessons } from '../../lessons/hooks/useLessons';
import { QuizMarkdown } from '../components/QuizMarkdown';
import {
  formatDurationSeconds,
  type QuizAttemptDetail,
  type QuizQuestion,
} from '../types';

type ViewMode = 'INTRO' | 'TAKING' | 'RESULT';

function shuffleQuestions(list: QuizQuestion[]): QuizQuestion[] {
  const copy = [...list];
  for (let i = copy.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}

export function QuizRunnerPage() {
  const { slug } = useParams();
  const { data: quiz, isLoading, isError, error } = useQuizDetail(slug);
  const { data: courseLessons } = useCourseLessons(quiz?.courseSlug);
  const { data: courseQuizzes } = useCourseQuizzes(quiz?.courseSlug);
  const submitAttempt = useSubmitQuizAttempt(slug);

  const [viewMode, setViewMode] = useState<ViewMode>('INTRO');
  const [shuffleEnabled, setShuffleEnabled] = useState(false);
  const [activeQuestions, setActiveQuestions] = useState<QuizQuestion[]>([]);
  const [answers, setAnswers] = useState<Record<number, string>>({});
  const [secondsLeft, setSecondsLeft] = useState<number | null>(null);
  const [elapsedSeconds, setElapsedSeconds] = useState(0);
  const [onlyWrong, setOnlyWrong] = useState(false);
  const [currentResult, setCurrentResult] = useState<QuizAttemptDetail | null>(null);
  const [selectedHistoryAttemptId, setSelectedHistoryAttemptId] = useState<number | null>(
    null,
  );
  const [confirmUnanswered, setConfirmUnanswered] = useState(false);
  const [autoSubmitted, setAutoSubmitted] = useState(false);
  const [submitError, setSubmitError] = useState<string | null>(null);

  const autoSubmitTriggeredRef = useRef(false);
  const elapsedRef = useRef(0);

  const { data: historyAttemptDetail, isFetching: isFetchingHistory } =
    useQuizAttemptDetail(slug, selectedHistoryAttemptId);

  useEffect(() => {
    setViewMode('INTRO');
    setAnswers({});
    setSecondsLeft(null);
    setElapsedSeconds(0);
    elapsedRef.current = 0;
    setCurrentResult(null);
    setSelectedHistoryAttemptId(null);
    setOnlyWrong(false);
    setConfirmUnanswered(false);
    setAutoSubmitted(false);
    setSubmitError(null);
    autoSubmitTriggeredRef.current = false;
  }, [slug]);

  useEffect(() => {
    if (historyAttemptDetail && selectedHistoryAttemptId !== null) {
      setCurrentResult(historyAttemptDetail);
      setOnlyWrong(false);
      setViewMode('RESULT');
      window.scrollTo({ top: 0, behavior: 'smooth' });
    }
  }, [historyAttemptDetail, selectedHistoryAttemptId]);

  const isExam = quiz?.quizType === 'EXAM';
  const isMiniQuiz = quiz?.quizType === 'MINI_QUIZ';

  const nextLessonAfterCheckpoint = useMemo(() => {
    if (!quiz || !isMiniQuiz || quiz.afterLessonOrder == null || !courseLessons) {
      return null;
    }
    return (
      courseLessons.find((l) => l.lessonOrder === quiz.afterLessonOrder! + 1) ?? null
    );
  }, [quiz, isMiniQuiz, courseLessons]);

  const courseExam = useMemo(
    () => courseQuizzes?.find((q) => q.quizType === 'EXAM') ?? null,
    [courseQuizzes],
  );

  const doSubmit = useCallback(
    (isTimeout = false) => {
      if (!quiz || submitAttempt.isPending) return;
      setConfirmUnanswered(false);
      setSubmitError(null);
      const submissionAnswers = quiz.questions.map((q) => ({
        questionId: q.id,
        selectedOptionKey: answers[q.id] ?? null,
      }));
      submitAttempt.mutate(
        {
          answers: submissionAnswers,
          durationSeconds: elapsedRef.current,
        },
        {
          onSuccess: (result) => {
            setCurrentResult(result);
            setSelectedHistoryAttemptId(null);
            setOnlyWrong(false);
            setAutoSubmitted(isTimeout);
            setViewMode('RESULT');
            window.scrollTo({ top: 0, behavior: 'smooth' });
          },
          onError: () => {
            autoSubmitTriggeredRef.current = false;
            setSubmitError('Không thể nộp bài lúc này. Vui lòng thử lại.');
          },
        },
      );
    },
    [quiz, answers, submitAttempt],
  );

  // Elapsed timer (both modes) + countdown timer (EXAM mode)
  useEffect(() => {
    if (viewMode !== 'TAKING' || !quiz) return;
    const id = window.setInterval(() => {
      elapsedRef.current += 1;
      setElapsedSeconds(elapsedRef.current);
      if (isExam && quiz.timeLimitMinutes) {
        setSecondsLeft((prev) => {
          if (prev === null) return null;
          if (prev <= 1) return 0;
          return prev - 1;
        });
      }
    }, 1000);
    return () => window.clearInterval(id);
  }, [viewMode, quiz, isExam]);

  // Auto-submit when EXAM countdown reaches 0
  useEffect(() => {
    if (
      viewMode === 'TAKING' &&
      isExam &&
      secondsLeft === 0 &&
      !autoSubmitTriggeredRef.current
    ) {
      autoSubmitTriggeredRef.current = true;
      doSubmit(true);
    }
  }, [viewMode, isExam, secondsLeft, doSubmit]);

  const handleStart = () => {
    if (!quiz) return;
    const ordered = shuffleEnabled
      ? shuffleQuestions(quiz.questions)
      : [...quiz.questions];
    setActiveQuestions(ordered);
    setAnswers({});
    elapsedRef.current = 0;
    setElapsedSeconds(0);
    setSecondsLeft(
      quiz.quizType === 'EXAM' && quiz.timeLimitMinutes
        ? quiz.timeLimitMinutes * 60
        : null,
    );
    setCurrentResult(null);
    setSelectedHistoryAttemptId(null);
    setConfirmUnanswered(false);
    setAutoSubmitted(false);
    setSubmitError(null);
    autoSubmitTriggeredRef.current = false;
    setViewMode('TAKING');
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleSelectOption = (questionId: number, optionKey: string) => {
    // In MINI_QUIZ practice mode, lock each question once answered for instant feedback
    if (isMiniQuiz && answers[questionId] !== undefined) {
      return;
    }
    setAnswers((prev) => ({ ...prev, [questionId]: optionKey }));
  };

  const handleSubmitClick = () => {
    if (!quiz) return;
    const answeredCount = Object.keys(answers).length;
    if (isExam && answeredCount < quiz.questions.length && !confirmUnanswered) {
      setConfirmUnanswered(true);
      return;
    }
    doSubmit(false);
  };

  const answeredCount = Object.keys(answers).length;
  const totalCount = activeQuestions.length || quiz?.questions.length || 0;
  const isTimeLow = isExam && secondsLeft !== null && secondsLeft <= 120;

  if (isLoading) {
    return (
      <div className="mx-auto max-w-[920px] px-4 py-12 sm:px-6">
        <div className="cartoon-border h-64 rounded-[24px] bg-[var(--bg-surface)] animate-pulse" />
        <div className="cartoon-border mt-6 h-48 rounded-[24px] bg-[var(--bg-surface)] animate-pulse" />
      </div>
    );
  }

  if (isError || !quiz) {
    const isLocked = axios.isAxiosError(error) && error.response?.status === 403;
    if (isLocked) {
      return (
        <div className="mx-auto max-w-[720px] px-4 py-16 sm:px-6">
          <div className="cartoon-border cartoon-shadow flex flex-col items-center rounded-[24px] bg-[var(--bg-surface)] p-10 text-center">
            <div className="flex h-14 w-14 items-center justify-center rounded-2xl border-2 border-[var(--border-ink)] bg-[var(--accent-warning-bg)]">
              <Lock className="h-7 w-7 text-amber-600" />
            </div>
            <h1 className="mt-4 font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
              Bài kiểm tra chưa được mở khóa
            </h1>
            <p className="mt-2 max-w-md text-sm leading-relaxed text-[var(--text-muted)]">
              {extractApiError(
                error,
                'Bạn cần hoàn thành toàn bộ bài học của khóa học liên kết trước khi làm bài kiểm tra này.',
              )}
            </p>
            <div className="mt-6 flex flex-wrap items-center justify-center gap-3">
              <Link
                to="/courses"
                className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex items-center gap-2 rounded-full bg-[var(--accent-primary)] px-5 py-2.5 text-sm font-bold text-[var(--accent-on-primary)]"
              >
                <BookOpen className="h-4 w-4" />
                Đi tới khóa học
              </Link>
              <Link
                to="/exams"
                className="cartoon-btn cartoon-border inline-flex items-center gap-2 rounded-full bg-[var(--bg-surface-low)] px-5 py-2.5 text-sm font-bold text-[var(--text-heading)]"
              >
                <ArrowLeft className="h-4 w-4" />
                Về danh sách bài kiểm tra
              </Link>
            </div>
          </div>
        </div>
      );
    }

    return (
      <div className="mx-auto max-w-[720px] px-4 py-16 sm:px-6">
        <div className="cartoon-border cartoon-shadow flex flex-col items-center rounded-[24px] bg-[var(--bg-surface)] p-10 text-center">
          <AlertCircle className="h-12 w-12 text-rose-500" />
          <h1 className="mt-4 font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
            Không tìm thấy bài kiểm tra
          </h1>
          <p className="mt-2 text-sm text-[var(--text-muted)]">
            Đường dẫn có thể không đúng hoặc bạn cần kiểm tra lại kết nối Backend.
          </p>
          <Link
            to="/exams"
            className="cartoon-btn cartoon-border cartoon-shadow-sm mt-6 inline-flex items-center gap-2 rounded-full bg-[var(--accent-primary)] px-5 py-2.5 text-sm font-bold text-[var(--accent-on-primary)]"
          >
            <ArrowLeft className="h-4 w-4" />
            Về danh sách bài kiểm tra
          </Link>
        </div>
      </div>
    );
  }

  const wrongCount = currentResult
    ? currentResult.reviews.filter((r) => !r.isCorrect).length
    : 0;
  const visibleReviews = currentResult
    ? onlyWrong
      ? currentResult.reviews.filter((r) => !r.isCorrect)
      : currentResult.reviews
    : [];

  return (
    <div className="bg-leaf-grid pb-16">
      {/* Breadcrumb bar */}
      <div className="border-b-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)]">
        <div className="mx-auto flex max-w-[960px] flex-wrap items-center justify-between gap-2 px-4 py-3 text-xs font-semibold text-[var(--text-muted)] sm:px-6">
          <div className="flex flex-wrap items-center gap-1.5">
            <Link
              to={isExam ? '/exams' : `/courses/${quiz.courseSlug}`}
              className="hover:text-[var(--accent-primary)]"
            >
              {isExam ? 'Bài kiểm tra' : `Mô-đun ${quiz.courseModuleOrder}`}
            </Link>
            <ChevronRight className="h-3.5 w-3.5" />
            <span className="text-[var(--text-heading)]">{quiz.title}</span>
          </div>
          <Link
            to={`/courses/${quiz.courseSlug}`}
            className="font-bold text-[var(--accent-primary)] hover:underline"
          >
            Xem khóa học
          </Link>
        </div>
      </div>

      <div className="mx-auto mt-8 max-w-[960px] px-4 sm:px-6">
        {/* ==================== INTRO VIEW ==================== */}
        {viewMode === 'INTRO' && (
          <div className="space-y-6">
            <section className="cartoon-border cartoon-shadow rounded-[26px] bg-[var(--bg-surface)] p-6 sm:p-8">
              <div className="flex flex-wrap items-center gap-2">
                <span className="inline-flex items-center rounded-full border-2 border-[#241041] bg-[#241041] px-3 py-0.5 text-xs font-bold text-[#f7edff]">
                  Mô-đun {quiz.courseModuleOrder}
                </span>
                <span className="cartoon-border inline-flex items-center rounded-full bg-[var(--accent-secondary-bg)] px-3 py-0.5 text-xs font-bold text-[var(--accent-secondary-text)]">
                  {isExam ? 'Bài kiểm tra tổng hợp' : 'Mini-quiz ôn tập cụm bài'}
                </span>
                {quiz.passed && (
                  <span className="cartoon-border inline-flex items-center gap-1 rounded-full bg-[var(--accent-success-soft)] px-3 py-0.5 text-xs font-bold text-[var(--accent-success-text)]">
                    <CheckCircle2 className="h-3.5 w-3.5" />
                    Đã đạt ({quiz.bestScorePercent}%)
                  </span>
                )}
              </div>

              <h1 className="mt-4 font-[var(--font-display)] text-3xl leading-tight text-[var(--text-heading)] sm:text-4xl">
                {quiz.title}
              </h1>
              <p className="mt-3 text-base leading-relaxed text-[var(--text-muted)]">
                {quiz.description}
              </p>

              <div className="mt-6 grid grid-cols-1 gap-3 sm:grid-cols-3">
                <div className="rounded-2xl border-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)] p-4">
                  <p className="text-xs font-bold uppercase tracking-wide text-[var(--text-muted)]">
                    Số lượng câu hỏi
                  </p>
                  <p className="mt-1 font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
                    {quiz.questionCount} câu
                  </p>
                </div>
                <div className="rounded-2xl border-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)] p-4">
                  <p className="text-xs font-bold uppercase tracking-wide text-[var(--text-muted)]">
                    Thời gian gợi ý
                  </p>
                  <p className="mt-1 font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
                    {quiz.timeLimitMinutes ? `${quiz.timeLimitMinutes} phút` : 'Tự do'}
                  </p>
                </div>
                <div className="rounded-2xl border-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)] p-4">
                  <p className="text-xs font-bold uppercase tracking-wide text-[var(--text-muted)]">
                    Ngưỡng đạt
                  </p>
                  <p className="mt-1 font-[var(--font-display)] text-2xl text-[var(--accent-primary)]">
                    ≥ {quiz.passScorePercent}%
                  </p>
                </div>
              </div>

              <div className="mt-5 rounded-2xl border border-dashed border-[var(--border-subtle)] bg-[var(--accent-info-bg)]/40 p-4 text-sm text-[var(--text-primary)]">
                {isExam ? (
                  <p>
                    <strong>Chế độ thi ôn tập:</strong> Chọn đáp án cho các câu hỏi rồi
                    bấm <strong>Nộp bài kiểm tra</strong> để xem điểm và giải thích chi
                    tiết. Hết {quiz.timeLimitMinutes} phút hệ thống sẽ tự nộp bài.
                  </p>
                ) : (
                  <p>
                    <strong>Chế độ phản hồi ngay:</strong> Chọn đáp án nào hệ thống báo
                    đúng/sai kèm giải thích ngay lập tức để bạn củng cố kiến thức trước
                    khi học tiếp.
                  </p>
                )}
              </div>

              <div className="mt-6 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
                <label className="inline-flex items-center gap-2.5 text-sm font-bold text-[var(--text-heading)] cursor-pointer select-none">
                  <input
                    type="checkbox"
                    checked={shuffleEnabled}
                    onChange={(e) => setShuffleEnabled(e.target.checked)}
                    className="h-4 w-4 accent-[var(--accent-primary)] cursor-pointer"
                  />
                  <Shuffle className="h-4 w-4 text-[var(--accent-primary)]" />
                  <span>Xáo trộn thứ tự câu hỏi</span>
                </label>

                <button
                  type="button"
                  onClick={handleStart}
                  disabled={quiz.questions.length === 0}
                  className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center justify-center gap-2 rounded-full bg-[var(--accent-primary)] px-7 py-3 text-sm font-bold text-[var(--accent-on-primary)] cursor-pointer disabled:opacity-60"
                >
                  <Play className="h-4 w-4 fill-current" />
                  <span>
                    {quiz.attemptsCount > 0 ? 'Làm lại ngay' : 'Bắt đầu làm bài'}
                  </span>
                </button>
              </div>
            </section>

            {/* Recent Attempts History */}
            {quiz.recentAttempts.length > 0 && (
              <section className="cartoon-border cartoon-shadow rounded-[24px] bg-[var(--bg-surface)] p-6">
                <h2 className="flex items-center gap-2 font-[var(--font-display)] text-xl text-[var(--text-heading)]">
                  <History className="h-5 w-5 text-[var(--accent-primary)]" />
                  Lịch sử các lần làm bài ({quiz.attemptsCount})
                </h2>
                <div className="mt-4 space-y-2.5">
                  {quiz.recentAttempts.map((att) => (
                    <button
                      key={att.id}
                      type="button"
                      onClick={() => setSelectedHistoryAttemptId(att.id)}
                      className="cartoon-border flex w-full flex-wrap items-center justify-between gap-3 rounded-2xl bg-[var(--bg-surface-low)] px-4 py-3 text-left text-xs transition-colors hover:bg-[var(--bg-surface-container)] cursor-pointer"
                    >
                      <div className="flex items-center gap-2.5">
                        {att.passed ? (
                          <CheckCircle2 className="h-4 w-4 text-[var(--accent-primary)]" />
                        ) : (
                          <XCircle className="h-4 w-4 text-rose-500" />
                        )}
                        <span className="font-bold text-[var(--text-heading)]">
                          {att.correctCount}/{att.totalQuestions} câu đúng ({att.scorePercent}
                          %)
                        </span>
                        <span
                          className={`rounded-full px-2 py-0.5 text-[11px] font-bold ${
                            att.passed
                              ? 'bg-[var(--accent-success-soft)] text-[var(--accent-success-text)]'
                              : 'bg-[var(--accent-warning-bg)] text-[var(--accent-warning-text)]'
                          }`}
                        >
                          {att.passed ? 'Đạt' : 'Chưa đạt'}
                        </span>
                      </div>
                      <div className="flex items-center gap-3 text-[var(--text-muted)]">
                        <span className="inline-flex items-center gap-1">
                          <Clock className="h-3.5 w-3.5" />
                          {formatDurationSeconds(att.durationSeconds)}
                        </span>
                        <span>
                          {new Date(att.submittedAt).toLocaleString('vi-VN', {
                            day: '2-digit',
                            month: '2-digit',
                            year: 'numeric',
                            hour: '2-digit',
                            minute: '2-digit',
                          })}
                        </span>
                        <span className="font-bold text-[var(--accent-primary)]">
                          Xem lại →
                        </span>
                      </div>
                    </button>
                  ))}
                </div>
                {isFetchingHistory && (
                  <p className="mt-2 text-xs font-semibold text-[var(--text-muted)]">
                    Đang tải chi tiết lần làm bài...
                  </p>
                )}
              </section>
            )}
          </div>
        )}

        {/* ==================== TAKING VIEW ==================== */}
        {viewMode === 'TAKING' && (
          <div className="space-y-6">
            {/* Sticky Status Bar */}
            <div className="cartoon-border cartoon-shadow-sm sticky top-[82px] z-30 rounded-2xl bg-[var(--bg-surface)]/95 p-4 backdrop-blur-md">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <div className="flex items-center gap-3">
                  <span className="font-[var(--font-display)] text-lg text-[var(--text-heading)]">
                    Đã chọn: {answeredCount}/{totalCount}
                  </span>
                  {isExam && secondsLeft !== null ? (
                    <span
                      className={`cartoon-border inline-flex items-center gap-1.5 rounded-full px-3 py-1 font-[var(--font-mono)] text-xs font-bold ${
                        isTimeLow
                          ? 'bg-amber-100 text-amber-800 border-amber-500 animate-pulse'
                          : 'bg-[var(--bg-surface-low)] text-[var(--text-heading)]'
                      }`}
                    >
                      <Timer className="h-3.5 w-3.5" />
                      {formatDurationSeconds(secondsLeft)}
                    </span>
                  ) : (
                    <span className="inline-flex items-center gap-1 text-xs font-semibold text-[var(--text-muted)]">
                      <Clock className="h-3.5 w-3.5" />
                      {formatDurationSeconds(elapsedSeconds)}
                    </span>
                  )}
                </div>

                <button
                  type="button"
                  onClick={handleSubmitClick}
                  disabled={submitAttempt.isPending}
                  className="cartoon-btn cartoon-border cartoon-shadow-sm rounded-full bg-[var(--accent-primary)] px-5 py-2 text-xs font-bold text-[var(--accent-on-primary)] cursor-pointer disabled:opacity-60"
                >
                  {submitAttempt.isPending
                    ? 'Đang chấm...'
                    : isExam
                      ? 'Nộp bài kiểm tra'
                      : 'Hoàn thành Mini-quiz'}
                </button>
              </div>

              {/* Question Navigator Pills */}
              <div className="mt-3 flex flex-wrap gap-1.5">
                {activeQuestions.map((q, idx) => {
                  const chosen = answers[q.id];
                  const isCorrectInstant =
                    isMiniQuiz && chosen !== undefined && chosen === q.correctOptionKey;
                  const isWrongInstant =
                    isMiniQuiz && chosen !== undefined && chosen !== q.correctOptionKey;
                  return (
                    <a
                      key={q.id}
                      href={`#question-${q.id}`}
                      className={`inline-flex h-7 w-7 items-center justify-center rounded-lg border-2 text-xs font-bold transition-colors ${
                        isCorrectInstant
                          ? 'border-[var(--border-ink)] bg-spring-leaf text-[#181d17]'
                          : isWrongInstant
                            ? 'border-[var(--border-ink)] bg-rose-200 text-rose-900'
                            : chosen !== undefined
                              ? 'border-[var(--border-ink)] bg-[var(--accent-secondary-bg)] text-[var(--accent-secondary-text)]'
                              : 'border-[var(--border-subtle)] bg-[var(--bg-surface-low)] text-[var(--text-muted)]'
                      }`}
                    >
                      {idx + 1}
                    </a>
                  );
                })}
              </div>

              {confirmUnanswered && (
                <div className="mt-3 flex flex-wrap items-center justify-between gap-2 rounded-xl border-2 border-amber-500 bg-amber-50 px-3.5 py-2 text-xs font-semibold text-amber-900">
                  <span>
                    Bạn còn {totalCount - answeredCount} câu chưa trả lời. Bạn vẫn muốn
                    nộp bài ngay?
                  </span>
                  <div className="flex gap-2">
                    <button
                      type="button"
                      onClick={() => setConfirmUnanswered(false)}
                      className="rounded-full border border-amber-600 bg-white px-3 py-1 font-bold cursor-pointer"
                    >
                      Làm tiếp
                    </button>
                    <button
                      type="button"
                      onClick={() => doSubmit(false)}
                      className="rounded-full bg-amber-600 px-3 py-1 font-bold text-white cursor-pointer"
                    >
                      Vẫn nộp bài
                    </button>
                  </div>
                </div>
              )}

              {submitError && (
                <p className="mt-2 text-xs font-bold text-rose-600">{submitError}</p>
              )}
            </div>

            {/* Question List */}
            <div className="space-y-5">
              {activeQuestions.map((question, index) => {
                const selectedKey = answers[question.id];
                const revealed = isMiniQuiz && selectedKey !== undefined;
                const isRight = revealed && selectedKey === question.correctOptionKey;

                return (
                  <article
                    key={question.id}
                    id={`question-${question.id}`}
                    className="cartoon-border cartoon-shadow-sm scroll-mt-44 rounded-[22px] bg-[var(--bg-surface)] p-5 sm:p-6"
                  >
                    <div className="flex items-center gap-2">
                      <span className="inline-flex items-center rounded-full border-2 border-[#241041] bg-[#241041] px-2.5 py-0.5 text-[11px] font-bold text-[#f7edff]">
                        Câu {index + 1}/{activeQuestions.length}
                      </span>
                      {revealed && (
                        <span
                          className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-[11px] font-bold ${
                            isRight
                              ? 'bg-[var(--accent-success-soft)] text-[var(--accent-success-text)]'
                              : 'bg-rose-100 text-rose-700'
                          }`}
                        >
                          {isRight ? (
                            <>
                              <CheckCircle2 className="h-3.5 w-3.5" />
                              Chính xác!
                            </>
                          ) : (
                            <>
                              <XCircle className="h-3.5 w-3.5" />
                              Chưa đúng
                            </>
                          )}
                        </span>
                      )}
                    </div>

                    <div className="mt-3 font-medium text-[var(--text-heading)]">
                      <QuizMarkdown content={question.promptMarkdown} />
                    </div>

                    <div className="mt-4 space-y-2.5">
                      {question.options.map((option) => {
                        const isSelected = selectedKey === option.optionKey;
                        const isCorrectOpt =
                          revealed && option.optionKey === question.correctOptionKey;
                        const isWrongSelected = revealed && isSelected && !isCorrectOpt;

                        let styleClass =
                          'border-[var(--border-subtle)] bg-[var(--bg-surface-low)] hover:border-[var(--border-ink)] hover:bg-[var(--bg-surface-container)]';
                        if (isCorrectOpt) {
                          styleClass =
                            'border-[var(--accent-primary)] bg-[var(--accent-success-soft)] text-[var(--text-heading)]';
                        } else if (isWrongSelected) {
                          styleClass =
                            'border-rose-500 bg-rose-50 text-rose-900 dark:bg-rose-950/40 dark:text-rose-100';
                        } else if (isSelected) {
                          styleClass =
                            'border-[var(--border-ink)] bg-[var(--accent-secondary-bg)] text-[var(--accent-secondary-text)]';
                        }

                        return (
                          <button
                            key={option.optionKey}
                            type="button"
                            onClick={() =>
                              handleSelectOption(question.id, option.optionKey)
                            }
                            disabled={revealed}
                            className={`flex w-full items-start gap-3 rounded-2xl border-2 p-3.5 text-left transition-colors ${styleClass} ${
                              revealed ? 'cursor-default' : 'cursor-pointer'
                            }`}
                          >
                            <span
                              className={`inline-flex h-7 w-7 shrink-0 items-center justify-center rounded-lg border-2 border-[var(--border-ink)] text-xs font-bold ${
                                isCorrectOpt
                                  ? 'bg-[var(--accent-primary)] text-[var(--accent-on-primary)]'
                                  : isWrongSelected
                                    ? 'bg-rose-500 text-white'
                                    : isSelected
                                      ? 'bg-[#241041] text-[#f7edff]'
                                      : 'bg-[var(--bg-surface)] text-[var(--text-heading)]'
                              }`}
                            >
                              {option.optionKey}
                            </span>
                            <div className="min-w-0 flex-1 pt-0.5">
                              <QuizMarkdown content={option.contentMarkdown} compact />
                            </div>
                          </button>
                        );
                      })}
                    </div>

                    {revealed && question.explanationMarkdown && (
                      <div className="mt-4 rounded-xl border-2 border-[var(--accent-primary)] bg-[var(--accent-success-soft)]/55 p-4">
                        <p className="mb-1 text-xs font-bold uppercase tracking-wide text-[var(--accent-success-text)]">
                          Giải thích (Đáp án đúng: {question.correctOptionKey})
                        </p>
                        <QuizMarkdown content={question.explanationMarkdown} compact />
                      </div>
                    )}
                  </article>
                );
              })}
            </div>

            <div className="flex justify-center pt-2">
              <button
                type="button"
                onClick={handleSubmitClick}
                disabled={submitAttempt.isPending}
                className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center gap-2 rounded-full bg-[var(--accent-primary)] px-8 py-3.5 text-sm font-bold text-[var(--accent-on-primary)] cursor-pointer disabled:opacity-60"
              >
                <Award className="h-4 w-4" />
                <span>
                  {submitAttempt.isPending
                    ? 'Đang chấm điểm...'
                    : isExam
                      ? 'Nộp bài kiểm tra'
                      : 'Hoàn thành & Lưu kết quả Mini-quiz'}
                </span>
              </button>
            </div>
          </div>
        )}

        {/* ==================== RESULT & REVIEW VIEW ==================== */}
        {viewMode === 'RESULT' && currentResult && (
          <div className="space-y-6">
            <section
              className={`cartoon-border cartoon-shadow rounded-[26px] p-6 text-center sm:p-8 ${
                currentResult.passed
                  ? 'bg-[var(--accent-success-soft)]/70'
                  : 'bg-[var(--accent-warning-bg)]/60'
              }`}
            >
              {autoSubmitted && (
                <p className="mb-3 inline-flex items-center gap-1.5 rounded-full border border-amber-500 bg-amber-100 px-3 py-1 text-xs font-bold text-amber-900">
                  <Timer className="h-3.5 w-3.5" />
                  Đã hết giờ — hệ thống tự động nộp bài của bạn.
                </p>
              )}
              <div className="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl border-2 border-[var(--border-ink)] bg-[var(--bg-surface)]">
                {currentResult.passed ? (
                  <Award className="h-8 w-8 text-[var(--accent-primary)]" />
                ) : (
                  <Target className="h-8 w-8 text-amber-600" />
                )}
              </div>
              <h1 className="mt-4 font-[var(--font-display)] text-3xl text-[var(--text-heading)] sm:text-4xl">
                {currentResult.passed
                  ? 'Chúc mừng! Bạn đã đạt!'
                  : 'Cố lên! Chưa đạt ngưỡng điểm'}
              </h1>
              <p className="mt-2 font-[var(--font-display)] text-5xl text-[var(--text-heading)]">
                {currentResult.scorePercent}%
              </p>
              <p className="mt-2 text-sm font-semibold text-[var(--text-muted)]">
                Đúng {currentResult.correctCount}/{currentResult.totalQuestions} câu ·
                Ngưỡng đạt: {currentResult.passScorePercent}% · Thời gian:{' '}
                {formatDurationSeconds(currentResult.durationSeconds)}
              </p>

              <div className="mt-6 flex flex-wrap items-center justify-center gap-3">
                <button
                  type="button"
                  onClick={handleStart}
                  className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex items-center gap-2 rounded-full bg-[var(--bg-surface)] px-5 py-2.5 text-sm font-bold text-[var(--text-heading)] cursor-pointer"
                >
                  <RotateCcw className="h-4 w-4" />
                  <span>Làm lại</span>
                </button>

                {isMiniQuiz && nextLessonAfterCheckpoint ? (
                  <Link
                    to={`/lessons/${nextLessonAfterCheckpoint.slug}`}
                    className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-2.5 text-sm font-bold text-[var(--accent-on-primary)]"
                  >
                    <span>Tiếp tục bài {nextLessonAfterCheckpoint.lessonOrder}</span>
                    <ArrowRight className="h-4 w-4" />
                  </Link>
                ) : isMiniQuiz && courseExam ? (
                  courseExam.unlocked ? (
                    <Link
                      to={`/exams/${courseExam.slug}`}
                      className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-2.5 text-sm font-bold text-[var(--accent-on-primary)]"
                    >
                      <span>Làm bài kiểm tra mô-đun</span>
                      <ArrowRight className="h-4 w-4" />
                    </Link>
                  ) : (
                    <Link
                      to={`/courses/${quiz.courseSlug}`}
                      className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-2.5 text-sm font-bold text-[var(--accent-on-primary)]"
                    >
                      <BookOpen className="h-4 w-4" />
                      <span>Hoàn thành khóa học để mở bài kiểm tra</span>
                    </Link>
                  )
                ) : (
                  <Link
                    to="/exams"
                    className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-2.5 text-sm font-bold text-[var(--accent-on-primary)]"
                  >
                    <span>Về danh sách bài kiểm tra</span>
                    <ArrowRight className="h-4 w-4" />
                  </Link>
                )}
              </div>
            </section>

            {/* Filter Toggle */}
            <div className="flex flex-wrap items-center justify-between gap-3">
              <h2 className="font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
                Xem lại chi tiết
              </h2>
              <button
                type="button"
                onClick={() => setOnlyWrong((prev) => !prev)}
                className={`cartoon-btn cartoon-border inline-flex items-center gap-1.5 rounded-full px-4 py-2 text-xs font-bold cursor-pointer ${
                  onlyWrong
                    ? 'bg-rose-500 text-white'
                    : 'bg-[var(--bg-surface)] text-[var(--text-heading)]'
                }`}
              >
                <Filter className="h-3.5 w-3.5" />
                <span>
                  {onlyWrong
                    ? `Đang lọc câu sai (${wrongCount})`
                    : `Chỉ xem câu làm sai (${wrongCount})`}
                </span>
              </button>
            </div>

            {visibleReviews.length === 0 ? (
              <div className="cartoon-border rounded-2xl bg-[var(--bg-surface)] p-8 text-center">
                <CheckCircle2 className="mx-auto h-8 w-8 text-[var(--accent-primary)]" />
                <p className="mt-2 font-bold text-[var(--text-heading)]">
                  Tuyệt vời! Bạn không có câu nào làm sai.
                </p>
              </div>
            ) : (
              <div className="space-y-4">
                {visibleReviews.map((review) => (
                  <article
                    key={review.questionId}
                    className="cartoon-border cartoon-shadow-sm rounded-[22px] bg-[var(--bg-surface)] p-5 sm:p-6"
                  >
                    <div className="flex flex-wrap items-center gap-2">
                      <span className="inline-flex items-center rounded-full border-2 border-[#241041] bg-[#241041] px-2.5 py-0.5 text-[11px] font-bold text-[#f7edff]">
                        Câu {review.questionOrder}
                      </span>
                      {review.isCorrect ? (
                        <span className="inline-flex items-center gap-1 rounded-full bg-[var(--accent-success-soft)] px-2.5 py-0.5 text-[11px] font-bold text-[var(--accent-success-text)]">
                          <CheckCircle2 className="h-3.5 w-3.5" />
                          Đúng
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1 rounded-full bg-rose-100 px-2.5 py-0.5 text-[11px] font-bold text-rose-700">
                          <XCircle className="h-3.5 w-3.5" />
                          {review.selectedOptionKey
                            ? `Sai (Bạn chọn ${review.selectedOptionKey})`
                            : 'Chưa trả lời'}
                        </span>
                      )}
                    </div>

                    <div className="mt-3 font-medium text-[var(--text-heading)]">
                      <QuizMarkdown content={review.promptMarkdown} />
                    </div>

                    <div className="mt-4 space-y-2">
                      {review.options.map((opt) => {
                        const isCorrectOpt = opt.optionKey === review.correctOptionKey;
                        const isWrongUser =
                          opt.optionKey === review.selectedOptionKey && !isCorrectOpt;
                        return (
                          <div
                            key={opt.optionKey}
                            className={`flex items-start gap-3 rounded-xl border-2 p-3 ${
                              isCorrectOpt
                                ? 'border-[var(--accent-primary)] bg-[var(--accent-success-soft)]/70'
                                : isWrongUser
                                  ? 'border-rose-500 bg-rose-50 dark:bg-rose-950/40'
                                  : 'border-[var(--border-subtle)] bg-[var(--bg-surface-low)]'
                            }`}
                          >
                            <span
                              className={`inline-flex h-6 w-6 shrink-0 items-center justify-center rounded-md border border-[var(--border-ink)] text-xs font-bold ${
                                isCorrectOpt
                                  ? 'bg-[var(--accent-primary)] text-[var(--accent-on-primary)]'
                                  : isWrongUser
                                    ? 'bg-rose-500 text-white'
                                    : 'bg-[var(--bg-surface)] text-[var(--text-heading)]'
                              }`}
                            >
                              {opt.optionKey}
                            </span>
                            <div className="min-w-0 flex-1">
                              <QuizMarkdown content={opt.contentMarkdown} compact />
                            </div>
                          </div>
                        );
                      })}
                    </div>

                    <div className="mt-4 rounded-xl border border-dashed border-[var(--accent-primary)] bg-[var(--bg-surface-low)] p-3.5 text-sm">
                      <p className="mb-1 text-xs font-bold uppercase tracking-wide text-[var(--accent-primary)]">
                        Giải thích (Đáp án đúng: {review.correctOptionKey})
                      </p>
                      <QuizMarkdown content={review.explanationMarkdown} compact />
                    </div>
                  </article>
                ))}
              </div>
            )}
          </div>
        )}
      </div>
    </div>
  );
}
