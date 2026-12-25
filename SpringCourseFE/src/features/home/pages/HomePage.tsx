import { Link } from 'react-router-dom';
import {
  ArrowRight,
  BookOpen,
  CheckCircle2,
  Clock,
  Compass,
  Lightbulb,
  Play,
  Rocket,
  Sparkles,
  Target,
  Wrench,
} from 'lucide-react';
import { useCourses } from '../../courses/hooks/useCourses';
import { useProgressSummary } from '../../lessons/hooks/useLessons';
import { COURSE_LEVEL_META, parseTechStack } from '../../courses/types';
import { useAuth } from '../../../lib/auth';

export function HomePage() {
  const { user, isAuthenticated } = useAuth();
  const { data: courses, isLoading: coursesLoading } = useCourses();
  const { data: progress, isLoading: progressLoading } = useProgressSummary();

  const totalHours = courses?.reduce((sum, item) => sum + (item.durationHours ?? 0), 0) ?? 47;
  const totalCoursesCount = courses?.length ?? 7;
  const totalLessons = progress?.totalLessons ?? 41;
  const completedLessons = progress?.completedLessons ?? 0;
  const overallPercent = progress?.overallProgressPercent ?? 0;

  const recommendedLessonHref = isAuthenticated
    ? progress?.nextRecommendedLessonSlug
      ? `/lessons/${progress.nextRecommendedLessonSlug}`
      : '/courses'
    : '/auth?tab=register';

  return (
    <div className="bg-leaf-grid">
      {/* 1. Hero Section */}
      <section className="mx-auto max-w-[1200px] px-4 pb-16 pt-10 sm:px-6 sm:pb-20 sm:pt-14">
        <div className="grid grid-cols-1 items-center gap-10 lg:grid-cols-12">
          <div className="lg:col-span-7">
            <span className="cartoon-border inline-flex items-center gap-2 rounded-full bg-[var(--accent-secondary-bg)] px-4 py-1.5 text-xs font-bold text-[var(--accent-secondary-text)]">
              <Sparkles className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
              Spring Boot 4.2 · Java 21–25 · Problem-Driven Teaching
            </span>

            <h1 className="mt-5 font-[var(--font-display)] text-4xl leading-[1.12] text-[var(--text-heading)] sm:text-5xl lg:text-[52px]">
              Làm chủ Java Spring Boot bằng hình ảnh &amp; tư duy giải quyết vấn đề
            </h1>

            <p className="mt-5 max-w-xl text-base leading-relaxed text-[var(--text-muted)] sm:text-lg">
              Không học vẹt annotation. Mỗi bài học tại SpringLeaf bắt đầu từ một sự cố
              thực tế, dẫn dắt bạn tự khám phá cơ chế lõi của Spring Framework 7, REST
              API, JPA/SQL, Security 7 và kiểm thử tự động.
            </p>

            <div className="mt-8 flex flex-wrap items-center gap-3.5">
              <Link
                to={recommendedLessonHref}
                className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center gap-2 rounded-full bg-[var(--accent-primary)] px-6 py-3.5 text-sm font-bold text-[var(--accent-on-primary)]"
              >
                <Play className="h-4 w-4 fill-current" />
                <span>
                  {completedLessons > 0 ? 'Học tiếp bài kế tiếp' : 'Bắt đầu học từ Bài 1'}
                </span>
              </Link>

              <Link
                to="/courses"
                className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center gap-2 rounded-full bg-[var(--bg-surface)] px-6 py-3.5 text-sm font-bold text-[var(--text-heading)]"
              >
                <Compass className="h-4 w-4" />
                <span>Xem lộ trình {totalCoursesCount} mô-đun</span>
              </Link>
            </div>

            <div className="mt-8 flex flex-wrap gap-3">
              {[
                { label: `${totalCoursesCount} Mô-đun`, sub: 'Java Core → Production' },
                { label: `${totalLessons} Bài học`, sub: '8 phần trực quan' },
                { label: `${totalLessons * 2} Check-in`, sub: 'Có gợi ý & đáp án' },
                { label: `${totalHours} Giờ`, sub: 'Tự học chủ động' },
              ].map((stat) => (
                <div
                  key={stat.label}
                  className="cartoon-border cartoon-shadow-sm rounded-2xl bg-[var(--bg-surface)] px-4 py-2.5"
                >
                  <p className="font-[var(--font-display)] text-lg leading-none text-[var(--accent-primary)]">
                    {stat.label}
                  </p>
                  <p className="mt-1 text-[11px] font-semibold text-[var(--text-muted)]">
                    {stat.sub}
                  </p>
                </div>
              ))}
            </div>
          </div>

          <div className="lg:col-span-5">
            <div className="relative mx-auto max-w-[460px]">
              <div className="cartoon-border cartoon-shadow-green overflow-hidden rounded-[26px] bg-[var(--bg-surface)] p-2.5">
                <img
                  src="/images/hero_spring_leaf_pen.jpg"
                  alt="Minh họa cartoon SpringLeaf Cartoon Academy"
                  className="aspect-[4/3] w-full rounded-[18px] border-2 border-[var(--border-ink)] object-cover"
                />
              </div>
              <div className="cartoon-border cartoon-shadow-sm absolute -bottom-4 -left-3 flex items-center gap-2 rounded-2xl bg-[var(--bg-band-plum)] px-4 py-2.5 text-white">
                <CheckCircle2 className="h-5 w-5 text-spring-leaf shrink-0" />
                <div className="leading-tight">
                  <p className="text-xs font-bold">Tiến độ của bạn</p>
                  <p className="text-[11px] text-[#d4bcf7]">
                    {completedLessons}/{totalLessons} bài ({overallPercent}%)
                  </p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* 2. Live Progress Dashboard Band (replaces Stitch Tuition/K18 section) */}
      <section className="border-y-2 border-[var(--border-ink)] bg-[var(--bg-band-plum)] py-16 text-[var(--text-on-plum)]">
        <div className="mx-auto max-w-[1200px] px-4 sm:px-6">
          <div className="flex flex-col justify-between gap-4 md:flex-row md:items-end">
            <div>
              <span className="inline-flex items-center gap-1.5 rounded-full border-2 border-spring-leaf/70 bg-spring-leaf/15 px-3 py-1 text-xs font-bold text-[#9cf29e]">
                <Target className="h-3.5 w-3.5" />
                Bảng tiến độ học tập trực tuyến
              </span>
              <h2 className="mt-3 font-[var(--font-display)] text-3xl text-white sm:text-4xl">
                {isAuthenticated && user ? (
                  <>
                    Hành trình chinh phục Spring Boot của{' '}
                    <span className="text-spring-leaf">{user.fullName}</span>
                  </>
                ) : (
                  'Đăng nhập để lưu tiến độ & mở khóa 36 bài học'
                )}
              </h2>
            </div>

            <Link
              to="/courses"
              className="inline-flex items-center gap-1.5 text-sm font-bold text-[#9cf29e] hover:underline"
            >
              <span>Mở toàn bộ lộ trình</span>
              <ArrowRight className="h-4 w-4" />
            </Link>
          </div>

          {!isAuthenticated ? (
            <div className="mt-8 rounded-[22px] border-2 border-[#f7edff]/30 bg-[var(--bg-band-plum-card)] p-6 cartoon-shadow-green flex flex-col gap-6 md:flex-row md:items-center md:justify-between">
              <div className="max-w-xl">
                <p className="text-base font-semibold text-white">
                  Tài khoản miễn phí bảo vệ bằng JWT (Access 15 phút / Refresh 7 ngày HttpOnly Cookie)
                </p>
                <p className="mt-2 text-sm leading-relaxed text-[#d4bcf7]">
                  Tạo tài khoản chỉ mất 10 giây để mở khóa toàn bộ nội dung 8 phần Problem-Driven
                  Teaching, 72 câu hỏi Check-in tương tác và lưu ghi chú cá nhân vào PostgreSQL.
                </p>
              </div>
              <div className="flex flex-wrap gap-3 shrink-0">
                <Link
                  to="/auth"
                  className="cartoon-btn-on-plum inline-flex items-center justify-center rounded-full border-2 border-[#f7edff] bg-[#241041] px-6 py-3 text-sm font-bold text-white"
                >
                  Đăng nhập
                </Link>
                <Link
                  to="/auth?tab=register"
                  className="cartoon-btn-on-plum inline-flex items-center justify-center gap-2 rounded-full border-2 border-[#f7edff] bg-spring-leaf px-6 py-3 text-sm font-bold text-[#181d17]"
                >
                  <Play className="h-4 w-4 fill-current" />
                  <span>Đăng ký miễn phí</span>
                </Link>
              </div>
            </div>
          ) : (
          <div className="mt-8 grid grid-cols-1 gap-6 lg:grid-cols-12">
            {/* Overall Progress Card */}
            <div className="rounded-[22px] border-2 border-[#f7edff]/30 bg-[var(--bg-band-plum-card)] p-6 cartoon-shadow-green lg:col-span-7">
              {progressLoading ? (
                <div className="space-y-4 animate-pulse">
                  <div className="h-6 w-48 rounded-lg bg-white/10" />
                  <div className="h-4 w-full rounded-full bg-white/10" />
                  <div className="h-20 w-full rounded-2xl bg-white/10" />
                </div>
              ) : (
                <>
                  <div className="flex flex-wrap items-end justify-between gap-3">
                    <div>
                      <p className="text-xs font-semibold uppercase tracking-wider text-[#d4bcf7]">
                        Tổng quan {totalCoursesCount} mô-đun
                      </p>
                      <p className="mt-1 font-[var(--font-display)] text-4xl text-white">
                        {overallPercent}%
                      </p>
                    </div>
                    <p className="rounded-full border border-[#d4bcf7]/30 bg-white/10 px-3.5 py-1 text-sm font-semibold text-white">
                      {completedLessons} / {totalLessons} bài đã hoàn thành
                    </p>
                  </div>

                  <div className="mt-4 h-4 w-full overflow-hidden rounded-full border-2 border-[#0d0619] bg-[#150b26]">
                    <div
                      className="h-full rounded-full bg-spring-leaf transition-all duration-500"
                      style={{ width: `${Math.min(100, Math.max(0, overallPercent))}%` }}
                    />
                  </div>

                  <div className="mt-6 grid grid-cols-2 gap-3 sm:grid-cols-3">
                    {(progress?.courses ?? []).map((course) => (
                      <Link
                        key={course.courseSlug}
                        to={`/courses/${course.courseSlug}`}
                        className="rounded-2xl border border-[#f7edff]/20 bg-[#241041]/80 p-3 transition-colors hover:border-spring-leaf"
                      >
                        <div className="flex items-center justify-between text-xs font-bold">
                          <span className="text-spring-leaf">M{course.moduleOrder}</span>
                          <span className="text-white">{course.progressPercent}%</span>
                        </div>
                        <p className="mt-1 line-clamp-1 text-xs font-medium text-[#d4bcf7]">
                          {course.courseTitle.replace(/^Mô-đun \d+:\s*/, '')}
                        </p>
                        <div className="mt-2 h-1.5 w-full overflow-hidden rounded-full bg-[#150b26]">
                          <div
                            className="h-full rounded-full bg-spring-leaf"
                            style={{ width: `${course.progressPercent}%` }}
                          />
                        </div>
                      </Link>
                    ))}
                  </div>
                </>
              )}
            </div>

            {/* Next Recommended Lesson Card */}
            <div className="flex flex-col justify-between rounded-[22px] border-2 border-[#241041] bg-[#f6fbf0] p-6 text-[#181d17] shadow-[4px_4px_0px_#0d0619] lg:col-span-5">
              <div>
                <span className="inline-flex items-center gap-1.5 rounded-full border-2 border-[#241041] bg-[#ecdcff] px-3 py-1 text-xs font-bold text-[#241041]">
                  <Rocket className="h-3.5 w-3.5" />
                  Bài học đề xuất tiếp theo
                </span>

                {progress?.nextRecommendedLessonSlug ? (
                  <>
                    <h3 className="mt-4 font-[var(--font-display)] text-2xl leading-snug text-[#241041]">
                      {progress.nextRecommendedLessonTitle}
                    </h3>
                    <p className="mt-2 text-sm leading-relaxed text-[#3f493d]">
                      Tiếp tục giữ nhịp học theo đúng thứ tự Mô-đun để mỗi khái niệm mới
                      đều dựa trên vấn đề bạn đã giải quyết trước đó.
                    </p>
                  </>
                ) : (
                  <>
                    <h3 className="mt-4 font-[var(--font-display)] text-2xl leading-snug text-[#241041]">
                      Xuất sắc! Bạn đã hoàn thành cả 30 bài học
                    </h3>
                    <p className="mt-2 text-sm leading-relaxed text-[#3f493d]">
                      Bạn có thể ôn lại các ghi chú cá nhân hoặc câu hỏi Check-in trong
                      bất kỳ mô-đun nào, hoặc đổi mã học viên trên thanh điều hướng để bắt
                      đầu lượt học mới.
                    </p>
                  </>
                )}
              </div>

              <div className="mt-6 flex flex-col gap-2.5">
                <Link
                  to={recommendedLessonHref}
                  className="cartoon-btn-on-plum inline-flex w-full items-center justify-center gap-2 rounded-full border-2 border-[#241041] bg-[#006b22] px-5 py-3 text-sm font-bold text-white"
                >
                  <Play className="h-4 w-4 fill-current" />
                  <span>
                    {progress?.nextRecommendedLessonSlug
                      ? 'Học bài này ngay'
                      : 'Xem lại danh sách khóa học'}
                  </span>
                </Link>
                {progress?.nextRecommendedCourseSlug && (
                  <Link
                    to={`/courses/${progress.nextRecommendedCourseSlug}`}
                    className="inline-flex w-full items-center justify-center gap-1 rounded-full py-2 text-xs font-bold text-[#241041] hover:underline"
                  >
                    <span>Xem mục lục mô-đun này</span>
                    <ArrowRight className="h-3.5 w-3.5" />
                  </Link>
                )}
              </div>
            </div>
          </div>
          )}
        </div>
      </section>

      {/* 3. Problem-Driven Teaching Method */}
      <section className="mx-auto max-w-[1200px] px-4 py-16 sm:px-6">
        <div className="text-center max-w-2xl mx-auto">
          <span className="cartoon-border inline-flex items-center rounded-full bg-[var(--accent-warning-bg)] px-3.5 py-1 text-xs font-bold text-[var(--accent-warning-text)]">
            Phương pháp sư phạm
          </span>
          <h2 className="mt-3 font-[var(--font-display)] text-3xl text-[var(--text-heading)] sm:text-4xl">
            Cấu trúc 8 phần Problem-Driven Teaching
          </h2>
          <p className="mt-3 text-sm leading-relaxed text-[var(--text-muted)] sm:text-base">
            Mỗi bài học được thiết kế để bạn hiểu tận gốc lý do công nghệ tồn tại thay vì
            chép lại đoạn code mẫu.
          </p>
        </div>

        <div className="mt-10 grid grid-cols-1 gap-6 md:grid-cols-3">
          {[
            {
              step: '01',
              icon: Lightbulb,
              title: 'Đặt vấn đề & Hình ảnh ẩn dụ',
              desc: 'Bắt đầu từ lỗi hoặc nút thắt thực tế (ví dụ phụ thuộc cứng, N+1 query, rò rỉ Entity) kết hợp ví dụ đời thường dễ nhớ kèm ranh giới ẩn dụ rõ ràng.',
              bg: 'bg-[var(--accent-warning-bg)] text-[var(--accent-warning-text)]',
            },
            {
              step: '02',
              icon: Wrench,
              title: 'Tự khám phá cơ chế lõi Spring 4.2',
              desc: 'Phân tích từng bước bằng mã nguồn Java 21–25 sạch (không comment thừa) cùng sơ đồ luồng xử lý của Container, Servlet, JPA và SecurityFilterChain.',
              bg: 'bg-[var(--accent-success-soft)] text-[var(--accent-success-text)]',
            },
            {
              step: '03',
              icon: CheckCircle2,
              title: 'Check-in & Ghi chú cá nhân',
              desc: 'Tự kiểm chứng kiến thức qua 2 câu hỏi Dự đoán / Suy ngẫm / Gỡ lỗi có gợi ý và đáp án chi tiết, lưu ghi chú riêng ngay trên hệ thống.',
              bg: 'bg-[var(--accent-secondary-bg)] text-[var(--accent-secondary-text)]',
            },
          ].map((item) => {
            const Icon = item.icon;
            return (
              <div
                key={item.step}
                className="cartoon-border cartoon-shadow rounded-[22px] bg-[var(--bg-surface)] p-6"
              >
                <div className="flex items-center justify-between">
                  <span
                    className={`cartoon-border inline-flex h-12 w-12 items-center justify-center rounded-2xl ${item.bg}`}
                  >
                    <Icon className="h-6 w-6" />
                  </span>
                  <span className="font-[var(--font-display)] text-2xl text-[var(--text-muted)]/60">
                    {item.step}
                  </span>
                </div>
                <h3 className="mt-4 font-[var(--font-display)] text-xl text-[var(--text-heading)]">
                  {item.title}
                </h3>
                <p className="mt-2 text-sm leading-relaxed text-[var(--text-muted)]">
                  {item.desc}
                </p>
              </div>
            );
          })}
        </div>
      </section>

      {/* 4. 6-Module Roadmap Timeline */}
      <section className="border-t-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)] py-16">
        <div className="mx-auto max-w-[1200px] px-4 sm:px-6">
          <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
            <div>
              <span className="cartoon-border inline-flex items-center rounded-full bg-[var(--accent-success-soft)] px-3.5 py-1 text-xs font-bold text-[var(--accent-success-text)]">
                Lộ trình chuẩn 2026
              </span>
              <h2 className="mt-3 font-[var(--font-display)] text-3xl text-[var(--text-heading)] sm:text-4xl">
                {totalCoursesCount} Mô-đun từ Java Core đến Production
              </h2>
            </div>

            <Link
              to="/courses"
              className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex items-center gap-1.5 rounded-full bg-[var(--bg-surface)] px-4 py-2 text-xs font-bold text-[var(--text-heading)] self-start sm:self-auto"
            >
              <span>Tìm kiếm &amp; lọc khóa học</span>
              <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>

          {coursesLoading ? (
            <div className="mt-8 grid grid-cols-1 gap-5 md:grid-cols-2">
              {Array.from({ length: 6 }).map((_, idx) => (
                <div
                  key={idx}
                  className="cartoon-border h-36 rounded-[22px] bg-[var(--bg-surface)] animate-pulse"
                />
              ))}
            </div>
          ) : (
            <div className="mt-8 grid grid-cols-1 gap-5 md:grid-cols-2">
              {(courses ?? []).map((course) => {
                const levelMeta = COURSE_LEVEL_META[course.level];
                const tags = parseTechStack(course.techStack).slice(0, 3);
                return (
                  <Link
                    key={course.id}
                    to={`/courses/${course.slug}`}
                    className="cartoon-border cartoon-shadow cartoon-card-interactive group flex gap-4 rounded-[22px] bg-[var(--bg-surface)] p-5"
                  >
                    <div className="cartoon-border flex h-14 w-14 shrink-0 items-center justify-center rounded-2xl bg-[var(--bg-band-plum)] font-[var(--font-display)] text-2xl text-spring-leaf">
                      {String(course.moduleOrder).padStart(2, '0')}
                    </div>
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <span
                          className={`rounded-full border border-[var(--border-ink)] px-2 py-0.5 text-[10px] font-bold ${levelMeta.badgeClassName}`}
                        >
                          {levelMeta.label}
                        </span>
                        <span className="inline-flex items-center gap-1 text-[11px] font-semibold text-[var(--text-muted)]">
                          <Clock className="h-3 w-3" /> {course.durationHours}h
                        </span>
                        <span className="inline-flex items-center gap-1 text-[11px] font-semibold text-[var(--text-muted)]">
                          <BookOpen className="h-3 w-3" /> {course.completedLessonsCount}/
                          {course.lessonsCount} bài
                        </span>
                      </div>

                      <h3 className="mt-2 font-[var(--font-display)] text-lg leading-snug text-[var(--text-heading)] group-hover:text-[var(--accent-primary)] transition-colors">
                        {course.title}
                      </h3>
                      <p className="mt-1 line-clamp-2 text-xs leading-relaxed text-[var(--text-muted)]">
                        {course.subtitle}
                      </p>

                      {tags.length > 0 && (
                        <div className="mt-2.5 flex flex-wrap gap-1.5">
                          {tags.map((tag) => (
                            <span
                              key={tag}
                              className="rounded-full bg-[var(--bg-surface-container)] px-2 py-0.5 text-[10px] font-semibold text-[var(--text-muted)]"
                            >
                              {tag}
                            </span>
                          ))}
                        </div>
                      )}
                    </div>
                  </Link>
                );
              })}
            </div>
          )}
        </div>
      </section>
    </div>
  );
}
