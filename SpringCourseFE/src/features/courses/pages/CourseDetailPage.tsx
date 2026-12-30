import { Link, useParams } from 'react-router-dom';
import {
  AlertCircle,
  ArrowLeft,
  ArrowRight,
  Award,
  BookOpen,
  CheckCircle2,
  ChevronRight,
  Circle,
  ClipboardCheck,
  Clock,
  Cpu,
  GraduationCap,
  Lock,
  Play,
  ShieldAlert,
  Target,
} from 'lucide-react';
import { useCourseDetail } from '../hooks/useCourses';
import { useCourseQuizzes } from '../../quizzes/hooks/useQuizzes';
import { isQuizUnlocked } from '../../quizzes/types';
import {
  COURSE_LEVEL_META,
  getCourseThumbnail,
  parseLearningOutcomes,
  parseTechStack,
} from '../types';

export function CourseDetailPage() {
  const { slug } = useParams();
  const { data: course, isLoading, isError } = useCourseDetail(slug);
  const { data: courseQuizzes } = useCourseQuizzes(slug);

  if (isLoading) {
    return (
      <div className="mx-auto max-w-[1200px] px-4 py-12 sm:px-6">
        <div className="cartoon-border h-72 rounded-[24px] bg-[var(--bg-surface)] animate-pulse" />
        <div className="mt-8 grid grid-cols-1 gap-6 lg:grid-cols-12">
          <div className="cartoon-border h-96 rounded-[24px] bg-[var(--bg-surface)] animate-pulse lg:col-span-8" />
          <div className="cartoon-border h-72 rounded-[24px] bg-[var(--bg-surface)] animate-pulse lg:col-span-4" />
        </div>
      </div>
    );
  }

  if (isError || !course) {
    return (
      <div className="mx-auto max-w-[800px] px-4 py-16 sm:px-6">
        <div className="cartoon-border cartoon-shadow flex flex-col items-center rounded-[24px] bg-[var(--bg-surface)] p-10 text-center">
          <AlertCircle className="h-12 w-12 text-rose-500" />
          <h1 className="mt-4 font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
            Không tìm thấy khóa học
          </h1>
          <p className="mt-2 text-sm text-[var(--text-muted)]">
            Đường dẫn mô-đun có thể không tồn tại hoặc Backend chưa sẵn sàng.
          </p>
          <Link
            to="/courses"
            className="cartoon-btn cartoon-border cartoon-shadow-sm mt-6 inline-flex items-center gap-2 rounded-full bg-[var(--accent-primary)] px-5 py-2.5 text-sm font-bold text-[var(--accent-on-primary)]"
          >
            <ArrowLeft className="h-4 w-4" />
            Quay lại danh sách khóa học
          </Link>
        </div>
      </div>
    );
  }

  const levelMeta = COURSE_LEVEL_META[course.level];
  const thumbnail = getCourseThumbnail(course.moduleOrder, course.thumbnailUrl);
  const outcomes = parseLearningOutcomes(course.learningOutcomes);
  const techTags = parseTechStack(course.techStack);
  const nextLesson =
    course.lessons.find((lesson) => !lesson.completed) ?? course.lessons[0];

  return (
    <div className="bg-leaf-grid pb-16">
      {/* Hero Banner */}
      <section className="border-b-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)] py-10">
        <div className="mx-auto max-w-[1200px] px-4 sm:px-6">
          {/* Breadcrumb */}
          <nav
            aria-label="Breadcrumb"
            className="mb-6 flex flex-wrap items-center gap-1.5 text-xs font-semibold text-[var(--text-muted)]"
          >
            <Link to="/" className="hover:text-[var(--accent-primary)]">
              Trang chủ
            </Link>
            <ChevronRight className="h-3.5 w-3.5" />
            <Link to="/courses" className="hover:text-[var(--accent-primary)]">
              Khóa học
            </Link>
            <ChevronRight className="h-3.5 w-3.5" />
            <span className="text-[var(--text-heading)]">Mô-đun {course.moduleOrder}</span>
          </nav>

          <div className="grid grid-cols-1 items-center gap-8 lg:grid-cols-12">
            <div className="lg:col-span-7">
              <div className="flex flex-wrap items-center gap-2">
                <span className="inline-flex items-center rounded-full border-2 border-[#241041] bg-[#241041] px-3 py-1 text-xs font-bold text-[#f7edff]">
                  Mô-đun {course.moduleOrder}
                </span>
                <span
                  className={`cartoon-border inline-flex items-center rounded-full px-3 py-1 text-xs font-bold ${levelMeta.badgeClassName}`}
                >
                  {levelMeta.label}
                </span>
                <span className="cartoon-border inline-flex items-center gap-1 rounded-full bg-[var(--bg-surface)] px-3 py-1 text-xs font-semibold text-[var(--text-heading)]">
                  <Clock className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
                  {course.durationHours} giờ · {course.lessons.length} bài học
                </span>
              </div>

              <h1 className="mt-4 font-[var(--font-display)] text-3xl leading-tight text-[var(--text-heading)] sm:text-4xl">
                {course.title}
              </h1>

              <p className="mt-3 text-base font-medium leading-relaxed text-[var(--text-primary)]">
                {course.subtitle}
              </p>

              <p className="mt-3 text-sm leading-relaxed text-[var(--text-muted)]">
                {course.description}
              </p>

              {/* Progress + CTA */}
              <div className="mt-6 flex flex-col gap-4 sm:flex-row sm:items-center">
                {nextLesson && (
                  <Link
                    to={`/lessons/${nextLesson.slug}`}
                    className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center justify-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-3 text-sm font-bold text-[var(--accent-on-primary)]"
                  >
                    <Play className="h-4 w-4 fill-current" />
                    <span>
                      {course.completedLessonsCount > 0 &&
                      course.completedLessonsCount < course.lessons.length
                        ? `Học tiếp: Bài ${nextLesson.lessonOrder}`
                        : course.completedLessonsCount >= course.lessons.length &&
                            course.lessons.length > 0
                          ? 'Ôn lại từ Bài 1'
                          : 'Bắt đầu học ngay'}
                    </span>
                  </Link>
                )}

                <div className="flex-1 max-w-xs">
                  <div className="mb-1 flex items-center justify-between text-xs font-bold">
                    <span className="text-[var(--text-muted)]">
                      {course.completedLessonsCount}/{course.lessons.length} bài đã xong
                    </span>
                    <span className="text-[var(--accent-primary)]">
                      {course.progressPercent}%
                    </span>
                  </div>
                  <div className="h-3 w-full overflow-hidden rounded-full border-2 border-[var(--border-ink)] bg-[var(--bg-surface)]">
                    <div
                      className="h-full rounded-full bg-spring-leaf transition-all duration-300"
                      style={{ width: `${course.progressPercent}%` }}
                    />
                  </div>
                </div>
              </div>
            </div>

            <div className="lg:col-span-5">
              <div className="cartoon-border cartoon-shadow overflow-hidden rounded-[24px] bg-[var(--bg-surface)] p-2">
                <img
                  src={thumbnail}
                  alt={course.title}
                  className="aspect-[16/10] w-full rounded-[16px] border-2 border-[var(--border-ink)] object-cover"
                />
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Main Content */}
      <div className="mx-auto mt-10 max-w-[1200px] px-4 sm:px-6">
        <div className="grid grid-cols-1 gap-8 lg:grid-cols-12">
          {/* Left Column */}
          <div className="space-y-8 lg:col-span-8">
            {/* Learning Outcomes */}
            {outcomes.length > 0 && (
              <section className="cartoon-border cartoon-shadow rounded-[24px] bg-[var(--bg-surface)] p-6">
                <h2 className="font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
                  Bạn sẽ làm được gì sau khóa học?
                </h2>
                <ul className="mt-4 grid grid-cols-1 gap-3 sm:grid-cols-2">
                  {outcomes.map((outcome, index) => (
                    <li
                      key={index}
                      className="flex items-start gap-2.5 rounded-2xl border border-[var(--border-subtle)] bg-[var(--bg-surface-low)] p-3.5 text-sm leading-relaxed text-[var(--text-primary)]"
                    >
                      <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-[var(--accent-primary)]" />
                      <span>{outcome}</span>
                    </li>
                  ))}
                </ul>
              </section>
            )}

            {/* Lessons Syllabus */}
            <section className="cartoon-border cartoon-shadow rounded-[24px] bg-[var(--bg-surface)] p-6">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <h2 className="font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
                  Nội dung chi tiết ({course.lessons.length} bài học)
                </h2>
                <span className="text-xs font-semibold text-[var(--text-muted)]">
                  Phương pháp Problem-Driven Teaching
                </span>
              </div>

              <div className="mt-5 space-y-3.5">
                {course.lessons.map((lesson) => {
                  const checkpoints = (courseQuizzes ?? []).filter(
                    (q) =>
                      q.quizType === 'MINI_QUIZ' &&
                      q.afterLessonOrder === lesson.lessonOrder,
                  );

                  return (
                    <div key={lesson.id} className="space-y-3">
                      <Link
                        to={`/lessons/${lesson.slug}`}
                        className={`cartoon-border cartoon-card-interactive group flex flex-col gap-3 rounded-2xl p-4 sm:flex-row sm:items-start ${
                          lesson.completed
                            ? 'bg-[var(--accent-success-soft)]/50'
                            : 'bg-[var(--bg-surface-low)]'
                        }`}
                      >
                        <div className="flex shrink-0 items-center gap-3 sm:pt-0.5">
                          {lesson.completed ? (
                            <CheckCircle2 className="h-6 w-6 text-[var(--accent-primary)]" />
                          ) : (
                            <Circle className="h-6 w-6 text-[var(--text-muted)]" />
                          )}
                          <span className="inline-flex h-8 w-8 items-center justify-center rounded-xl border-2 border-[var(--border-ink)] bg-[var(--bg-surface)] font-[var(--font-display)] text-sm text-[var(--text-heading)]">
                            {course.moduleOrder}.{lesson.lessonOrder}
                          </span>
                        </div>

                        <div className="min-w-0 flex-1">
                          <div className="flex flex-wrap items-center justify-between gap-2">
                            <h3 className="font-[var(--font-display)] text-lg leading-snug text-[var(--text-heading)] group-hover:text-[var(--accent-primary)] transition-colors">
                              {lesson.title}
                            </h3>
                            <span className="inline-flex items-center gap-1 rounded-full bg-[var(--bg-surface)] px-2.5 py-0.5 text-[11px] font-bold text-[var(--text-muted)] border border-[var(--border-subtle)] shrink-0">
                              <Clock className="h-3 w-3" />
                              {lesson.estimatedMinutes} phút
                            </span>
                          </div>

                          <p className="mt-1.5 text-sm leading-relaxed text-[var(--text-muted)]">
                            {lesson.summary}
                          </p>

                          <div className="mt-2.5 rounded-xl border border-dashed border-[var(--border-subtle)] bg-[var(--bg-surface)]/80 px-3 py-2 text-xs leading-relaxed text-[var(--text-primary)]">
                            <span className="font-bold text-[var(--accent-primary)]">
                              Bài toán đặt ra:{' '}
                            </span>
                            {lesson.problemStatement}
                          </div>
                        </div>

                        <div className="flex items-center justify-end sm:self-center">
                          <span className="inline-flex items-center gap-1 rounded-full px-3 py-1.5 text-xs font-bold text-[var(--accent-primary)] group-hover:translate-x-0.5 transition-transform">
                            <span>{lesson.completed ? 'Xem lại' : 'Học ngay'}</span>
                            <ArrowRight className="h-3.5 w-3.5" />
                          </span>
                        </div>
                      </Link>

                      {checkpoints.map((quiz) =>
                        isQuizUnlocked(quiz) ? (
                          <Link
                            key={quiz.id}
                            to={`/quizzes/${quiz.slug}`}
                            className={`cartoon-border cartoon-card-interactive ml-3 flex flex-col gap-3 rounded-2xl border-dashed p-4 sm:ml-8 sm:flex-row sm:items-center ${
                              quiz.passed
                                ? 'bg-[var(--accent-success-soft)]/60'
                                : 'bg-[var(--accent-secondary-bg)]/55'
                            }`}
                          >
                            <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border-2 border-[var(--border-ink)] bg-[var(--bg-surface)]">
                              {quiz.passed ? (
                                <CheckCircle2 className="h-5 w-5 text-[var(--accent-primary)]" />
                              ) : (
                                <ClipboardCheck className="h-5 w-5 text-[var(--accent-primary)]" />
                              )}
                            </div>
                            <div className="min-w-0 flex-1">
                              <div className="flex flex-wrap items-center gap-2">
                                <span className="inline-flex items-center rounded-full border border-[var(--border-ink)] bg-[#241041] px-2 py-0.5 text-[10px] font-bold uppercase text-[#f7edff]">
                                  Mini-quiz ôn tập
                                </span>
                                <span className="text-[11px] font-bold text-[var(--text-muted)]">
                                  {quiz.questionCount} câu · Phản hồi ngay
                                </span>
                                {quiz.attemptsCount > 0 && quiz.bestScorePercent !== null && (
                                  <span
                                    className={`rounded-full px-2 py-0.5 text-[10px] font-bold ${
                                      quiz.passed
                                        ? 'bg-[var(--accent-success-soft)] text-[var(--accent-success-text)]'
                                        : 'bg-[var(--accent-warning-bg)] text-[var(--accent-warning-text)]'
                                    }`}
                                  >
                                    {quiz.passed ? 'Đã đạt' : 'Cao nhất'}: {quiz.bestScorePercent}%
                                  </span>
                                )}
                              </div>
                              <h4 className="mt-1 font-[var(--font-display)] text-base text-[var(--text-heading)]">
                                {quiz.title}
                              </h4>
                            </div>
                            <span className="inline-flex shrink-0 items-center gap-1 rounded-full bg-[var(--bg-surface)] px-3.5 py-1.5 text-xs font-bold text-[var(--accent-primary)] border-2 border-[var(--border-ink)]">
                              <span>{quiz.attemptsCount > 0 ? 'Làm lại' : 'Làm mini-quiz'}</span>
                              <ArrowRight className="h-3.5 w-3.5" />
                            </span>
                          </Link>
                        ) : (
                          <div
                            key={quiz.id}
                            className="cartoon-border ml-3 flex flex-col gap-3 rounded-2xl border-dashed bg-[var(--bg-surface-low)]/85 p-4 opacity-90 sm:ml-8 sm:flex-row sm:items-center"
                          >
                            <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border-2 border-[var(--border-ink)] bg-[var(--bg-surface)] text-amber-500">
                              <Lock className="h-5 w-5" />
                            </div>
                            <div className="min-w-0 flex-1">
                              <div className="flex flex-wrap items-center gap-2">
                                <span className="inline-flex items-center rounded-full border border-[var(--border-ink)] bg-[#241041] px-2 py-0.5 text-[10px] font-bold uppercase text-[#f7edff]">
                                  Mini-quiz ôn tập
                                </span>
                                <span className="inline-flex items-center gap-1 rounded-full bg-[var(--accent-warning-bg)] px-2 py-0.5 text-[10px] font-bold text-[var(--accent-warning-text)]">
                                  <Lock className="h-3 w-3" />
                                  Chưa mở khóa
                                </span>
                                <span className="text-[11px] font-bold text-[var(--text-muted)]">
                                  {quiz.questionCount} câu · Phản hồi ngay
                                </span>
                              </div>
                              <h4 className="mt-1 font-[var(--font-display)] text-base text-[var(--text-heading)]">
                                {quiz.title}
                              </h4>
                            </div>
                            <span className="inline-flex shrink-0 items-center gap-1 rounded-full border border-[var(--border-subtle)] bg-[var(--bg-surface)] px-3.5 py-1.5 text-[11px] font-bold text-[var(--text-muted)]">
                              <Lock className="h-3 w-3 text-amber-500" />
                              <span>
                                Hoàn thành Bài 1 → {quiz.afterLessonOrder ?? course.lessons.length} để mở khóa
                              </span>
                            </span>
                          </div>
                        ),
                      )}
                    </div>
                  );
                })}

                {/* Standalone Module Exam Card */}
                {(courseQuizzes ?? [])
                  .filter((q) => q.quizType === 'EXAM')
                  .map((exam) =>
                    isQuizUnlocked(exam) ? (
                      <Link
                        key={exam.id}
                        to={`/exams/${exam.slug}`}
                        className="cartoon-border cartoon-shadow-green cartoon-card-interactive mt-4 flex flex-col gap-4 rounded-2xl bg-[var(--bg-band-plum)] p-5 text-white sm:flex-row sm:items-center"
                      >
                        <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl border-2 border-[#f7edff] bg-spring-leaf text-[#181d17]">
                          <Award className="h-6 w-6" />
                        </div>
                        <div className="min-w-0 flex-1">
                          <div className="flex flex-wrap items-center gap-2">
                            <span className="rounded-full bg-spring-leaf px-2.5 py-0.5 text-[10px] font-bold uppercase text-[#181d17]">
                              Bài kiểm tra tổng hợp
                            </span>
                            <span className="inline-flex items-center gap-1 text-xs font-semibold text-[#d4bcf7]">
                              <ClipboardCheck className="h-3.5 w-3.5" />
                              {exam.questionCount} câu
                            </span>
                            {exam.timeLimitMinutes && (
                              <span className="inline-flex items-center gap-1 text-xs font-semibold text-[#d4bcf7]">
                                <Clock className="h-3.5 w-3.5" />
                                {exam.timeLimitMinutes} phút
                              </span>
                            )}
                            <span className="inline-flex items-center gap-1 text-xs font-semibold text-[#d4bcf7]">
                              <Target className="h-3.5 w-3.5" />
                              Đạt ≥ {exam.passScorePercent}%
                            </span>
                          </div>
                          <h3 className="mt-1.5 font-[var(--font-display)] text-lg text-white">
                            {exam.title}
                          </h3>
                          {exam.attemptsCount > 0 && exam.bestScorePercent !== null && (
                            <p className="mt-1 text-xs font-bold text-spring-leaf">
                              Điểm cao nhất: {exam.bestScorePercent}% ({exam.attemptsCount} lần làm)
                            </p>
                          )}
                        </div>
                        <span className="cartoon-btn-on-plum inline-flex shrink-0 items-center justify-center gap-1.5 rounded-full border-2 border-[#f7edff] bg-spring-leaf px-5 py-2.5 text-xs font-bold text-[#181d17]">
                          <span>{exam.attemptsCount > 0 ? 'Làm lại' : 'Bắt đầu thi'}</span>
                          <ArrowRight className="h-3.5 w-3.5" />
                        </span>
                      </Link>
                    ) : (
                      <div
                        key={exam.id}
                        className="cartoon-border mt-4 flex flex-col gap-4 rounded-2xl border-dashed bg-[var(--bg-surface-low)] p-5 sm:flex-row sm:items-center"
                      >
                        <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl border-2 border-[var(--border-ink)] bg-[var(--bg-surface)] text-amber-500">
                          <Lock className="h-6 w-6" />
                        </div>
                        <div className="min-w-0 flex-1">
                          <div className="flex flex-wrap items-center gap-2">
                            <span className="rounded-full border border-[var(--border-ink)] bg-[#241041] px-2.5 py-0.5 text-[10px] font-bold uppercase text-[#f7edff]">
                              Bài kiểm tra tổng hợp
                            </span>
                            <span className="inline-flex items-center gap-1 rounded-full bg-[var(--accent-warning-bg)] px-2.5 py-0.5 text-[10px] font-bold text-[var(--accent-warning-text)]">
                              <Lock className="h-3 w-3" />
                              Đang khóa · Hoàn thành {exam.courseCompletedLessons}/{exam.courseTotalLessons} bài
                            </span>
                            <span className="inline-flex items-center gap-1 text-xs font-semibold text-[var(--text-muted)]">
                              <ClipboardCheck className="h-3.5 w-3.5" />
                              {exam.questionCount} câu
                            </span>
                            {exam.timeLimitMinutes && (
                              <span className="inline-flex items-center gap-1 text-xs font-semibold text-[var(--text-muted)]">
                                <Clock className="h-3.5 w-3.5" />
                                {exam.timeLimitMinutes} phút
                              </span>
                            )}
                          </div>
                          <h3 className="mt-1.5 font-[var(--font-display)] text-lg text-[var(--text-heading)]">
                            {exam.title}
                          </h3>
                          <p className="mt-1 text-xs text-[var(--text-muted)]">
                            Hoàn thành toàn bộ bài học trong khóa học này để mở khóa bài kiểm tra.
                          </p>
                        </div>
                        {nextLesson && (
                          <Link
                            to={`/lessons/${nextLesson.slug}`}
                            className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex shrink-0 items-center justify-center gap-1.5 rounded-full bg-[var(--bg-surface)] px-5 py-2.5 text-xs font-bold text-[var(--text-heading)]"
                          >
                            <span>Học tiếp</span>
                            <ArrowRight className="h-3.5 w-3.5" />
                          </Link>
                        )}
                      </div>
                    ),
                  )}
              </div>
            </section>
          </div>

          {/* Right Sticky Sidebar */}
          <aside className="space-y-6 lg:col-span-4">
            <div className="space-y-6 lg:sticky lg:top-24">
              {/* Prerequisites */}
              {course.prerequisites && (
                <section className="cartoon-border cartoon-shadow rounded-[22px] bg-[var(--bg-surface)] p-5">
                  <h3 className="flex items-center gap-2 font-[var(--font-display)] text-lg text-[var(--text-heading)]">
                    <ShieldAlert className="h-5 w-5 text-amber-500" />
                    Yêu cầu đầu vào
                  </h3>
                  <p className="mt-2.5 text-sm leading-relaxed text-[var(--text-muted)]">
                    {course.prerequisites}
                  </p>
                </section>
              )}

              {/* Tech Stack */}
              {techTags.length > 0 && (
                <section className="cartoon-border cartoon-shadow rounded-[22px] bg-[var(--bg-surface)] p-5">
                  <h3 className="flex items-center gap-2 font-[var(--font-display)] text-lg text-[var(--text-heading)]">
                    <Cpu className="h-5 w-5 text-[var(--accent-primary)]" />
                    Công nghệ sử dụng
                  </h3>
                  <div className="mt-3 flex flex-wrap gap-2">
                    {techTags.map((tag) => (
                      <span
                        key={tag}
                        className="cartoon-border rounded-full bg-[var(--accent-secondary-bg)] px-3 py-1 text-xs font-bold text-[var(--accent-secondary-text)]"
                      >
                        {tag}
                      </span>
                    ))}
                  </div>
                </section>
              )}

              {/* Quick Info */}
              <section className="cartoon-border cartoon-shadow-green rounded-[22px] bg-[var(--bg-band-plum)] p-5 text-white">
                <h3 className="flex items-center gap-2 font-[var(--font-display)] text-lg text-white">
                  <GraduationCap className="h-5 w-5 text-spring-leaf" />
                  Thông tin khóa học
                </h3>
                <dl className="mt-4 space-y-3 text-sm">
                  <div className="flex items-center justify-between border-b border-white/15 pb-2">
                    <dt className="text-[#d4bcf7]">Thời lượng</dt>
                    <dd className="font-bold">{course.durationHours} giờ</dd>
                  </div>
                  <div className="flex items-center justify-between border-b border-white/15 pb-2">
                    <dt className="text-[#d4bcf7]">Số bài học</dt>
                    <dd className="font-bold">{course.lessons.length} bài</dd>
                  </div>
                  <div className="flex items-center justify-between border-b border-white/15 pb-2">
                    <dt className="text-[#d4bcf7]">Tiến độ hiện tại</dt>
                    <dd className="font-bold text-spring-leaf">
                      {course.completedLessonsCount}/{course.lessons.length} (
                      {course.progressPercent}%)
                    </dd>
                  </div>
                  <div className="flex items-center justify-between">
                    <dt className="text-[#d4bcf7]">Giáo trình</dt>
                    <dd className="font-bold">{course.instructorName}</dd>
                  </div>
                </dl>

                {nextLesson && (
                  <Link
                    to={`/lessons/${nextLesson.slug}`}
                    className="cartoon-btn-on-plum mt-5 inline-flex w-full items-center justify-center gap-2 rounded-full border-2 border-[#f7edff] bg-spring-leaf px-4 py-2.5 text-sm font-bold text-[#181d17]"
                  >
                    <BookOpen className="h-4 w-4" />
                    <span>Vào học ngay</span>
                  </Link>
                )}
              </section>
            </div>
          </aside>
        </div>
      </div>
    </div>
  );
}
