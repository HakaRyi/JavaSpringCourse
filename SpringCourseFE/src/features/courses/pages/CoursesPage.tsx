import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  AlertCircle,
  ArrowRight,
  BookOpen,
  Clock,
  Layers,
  Search,
  ShieldCheck,
  Sparkles,
  X,
} from 'lucide-react';
import { useCourses } from '../hooks/useCourses';
import { CourseCard } from '../components/CourseCard';
import { COURSE_LEVEL_FILTERS, type Course, type CourseLevel } from '../types';

function computeTrackStats(courses: Course[]) {
  const totalLessons = courses.reduce((sum, c) => sum + (c.lessonsCount ?? 0), 0);
  const completedLessons = courses.reduce(
    (sum, c) => sum + (c.completedLessonsCount ?? 0),
    0,
  );
  const totalHours = courses.reduce((sum, c) => sum + (c.durationHours ?? 0), 0);
  const percent = totalLessons > 0 ? Math.round((completedLessons * 100) / totalLessons) : 0;
  const nextCourse =
    courses.find((c) => c.completedLessonsCount < c.lessonsCount) ?? courses[0];
  return { totalLessons, completedLessons, totalHours, percent, nextCourse };
}

export function CoursesPage() {
  const [selectedLevel, setSelectedLevel] = useState<CourseLevel | 'ALL'>('ALL');
  const [searchQuery, setSearchQuery] = useState('');

  // Unfiltered list for the 2 Learning Track summary cards
  const { data: allCourses } = useCourses({});
  // Filtered list for the course grid
  const { data: courses, isLoading, isError, refetch } = useCourses({
    level: selectedLevel,
    q: searchQuery,
  });

  const tracks = useMemo(() => {
    const list = allCourses ?? [];
    const foundation = list.filter((c) => c.moduleOrder >= 0 && c.moduleOrder <= 3);
    const production = list.filter((c) => c.moduleOrder >= 4 && c.moduleOrder <= 6);
    const aiEngineering = list.filter((c) => c.moduleOrder >= 7);
    return [
      {
        id: 'foundation',
        title: 'Java Core, Nền tảng Spring Boot & Dữ liệu',
        badge: 'Lộ trình 1 · Mô-đun 0–3',
        description:
          'Làm chắc Java 21/25 Core (OOP, Generics, Stream, Virtual Threads), IoC/DI, RESTful API chuẩn RFC 9457, JPA/Hibernate và tối ưu N+1 trên PostgreSQL.',
        icon: Layers,
        stats: computeTrackStats(foundation),
        dark: false,
      },
      {
        id: 'production',
        title: 'Bảo mật, Kiểm thử & Vận hành Production',
        badge: 'Lộ trình 2 · Mô-đun 4–6',
        description:
          'Làm chủ Spring Security 7 (JWT/OAuth2/MFA), kiểm thử với JUnit 6 & Testcontainers 2.0 và đóng gói vận hành thực tế.',
        icon: ShieldCheck,
        stats: computeTrackStats(production),
        dark: true,
      },
      {
        id: 'ai-engineering',
        title: 'AI Engineering Thực Chiến (L2c → L3a)',
        badge: 'Lộ trình 3 · Mô-đun 7–10',
        description:
          '66 bài học theo Problem-Driven Teaching & Simple Explanation: bản đồ 9 tầng AI, AI Agents, Hệ thống RAG và Kỹ thuật viết Prompt thực chiến.',
        icon: Sparkles,
        stats: computeTrackStats(aiEngineering),
        dark: false,
      },
    ];
  }, [allCourses]);

  return (
    <div className="bg-leaf-grid">
      <div className="mx-auto max-w-[1200px] px-4 py-10 sm:px-6 sm:py-12">
        {/* Page Header */}
        <section className="max-w-3xl">
          <span className="cartoon-border inline-flex items-center gap-1.5 rounded-full bg-[var(--accent-secondary-bg)] px-3.5 py-1 text-xs font-bold text-[var(--accent-secondary-text)]">
            <BookOpen className="h-3.5 w-3.5 text-[var(--accent-primary)]" />
            Giáo trình Spring Boot 4.2 Chuẩn 2026
          </span>
          <h1 className="mt-4 font-[var(--font-display)] text-3xl leading-tight text-[var(--text-heading)] sm:text-5xl">
            Khóa học &amp; Lộ trình Java Spring Boot &amp; AI
          </h1>
          <p className="mt-3 text-base leading-relaxed text-[var(--text-muted)]">
            11 mô-đun được nhóm thành 3 lộ trình rõ ràng. Học tuần tự từ Mô-đun 0 (Java Core),
            Spring Boot Production đến Mô-đun 7–10 (AI Engineering Thực Chiến) để nắm chắc bản chất.
          </p>
        </section>

        {/* 3 Learning Track Cards */}
        <section className="mt-10 grid grid-cols-1 gap-6 lg:grid-cols-3">
          {tracks.map((track) => {
            const Icon = track.icon;
            const { totalLessons, completedLessons, totalHours, percent, nextCourse } =
              track.stats;
            const targetHref = nextCourse ? `/courses/${nextCourse.slug}` : '/courses';

            return (
              <div
                key={track.id}
                className={
                  track.dark
                    ? 'cartoon-border cartoon-shadow-green flex flex-col justify-between rounded-[24px] bg-[var(--bg-band-plum)] p-6 text-[#f7edff]'
                    : 'cartoon-border cartoon-shadow flex flex-col justify-between rounded-[24px] bg-[var(--bg-surface)] p-6 text-[var(--text-primary)]'
                }
              >
                <div>
                  <div className="flex items-center justify-between gap-3">
                    <span
                      className={
                        track.dark
                          ? 'inline-flex items-center gap-1.5 rounded-full border-2 border-spring-leaf bg-spring-leaf/15 px-3 py-1 text-xs font-bold text-[#9cf29e]'
                          : 'cartoon-border inline-flex items-center gap-1.5 rounded-full bg-[var(--accent-success-soft)] px-3 py-1 text-xs font-bold text-[var(--accent-success-text)]'
                      }
                    >
                      <Icon className="h-3.5 w-3.5" />
                      {track.badge}
                    </span>
                    <span
                      className={
                        track.dark
                          ? 'text-xs font-bold text-[#d4bcf7]'
                          : 'text-xs font-bold text-[var(--text-muted)]'
                      }
                    >
                      {percent}% hoàn thành
                    </span>
                  </div>

                  <h2
                    className={`mt-4 font-[var(--font-display)] text-2xl ${
                      track.dark ? 'text-white' : 'text-[var(--text-heading)]'
                    }`}
                  >
                    {track.title}
                  </h2>
                  <p
                    className={`mt-2 text-sm leading-relaxed ${
                      track.dark ? 'text-[#d4bcf7]' : 'text-[var(--text-muted)]'
                    }`}
                  >
                    {track.description}
                  </p>
                </div>

                <div className="mt-6">
                  <div
                    className={`mb-2 flex items-center justify-between text-xs font-semibold ${
                      track.dark ? 'text-[#d4bcf7]' : 'text-[var(--text-muted)]'
                    }`}
                  >
                    <span className="inline-flex items-center gap-3">
                      <span className="inline-flex items-center gap-1">
                        <Clock className="h-3.5 w-3.5 text-spring-leaf" />
                        {totalHours} giờ
                      </span>
                      <span className="inline-flex items-center gap-1">
                        <BookOpen className="h-3.5 w-3.5 text-spring-leaf" />
                        {completedLessons}/{totalLessons} bài
                      </span>
                    </span>
                  </div>

                  <div
                    className={`h-3 w-full overflow-hidden rounded-full border-2 ${
                      track.dark
                        ? 'border-[#0d0619] bg-[#150b26]'
                        : 'border-[var(--border-ink)] bg-[var(--bg-surface-low)]'
                    }`}
                  >
                    <div
                      className="h-full rounded-full bg-spring-leaf transition-all duration-300"
                      style={{ width: `${percent}%` }}
                    />
                  </div>

                  <div className="mt-4 flex justify-end">
                    <Link
                      to={targetHref}
                      className={
                        track.dark
                          ? 'cartoon-btn-on-plum inline-flex items-center gap-1.5 rounded-full border-2 border-[#f7edff] bg-spring-leaf px-4 py-2 text-xs font-bold text-[#181d17]'
                          : 'cartoon-btn cartoon-border cartoon-shadow-sm inline-flex items-center gap-1.5 rounded-full bg-[var(--accent-primary)] px-4 py-2 text-xs font-bold text-[var(--accent-on-primary)]'
                      }
                    >
                      <span>
                        {completedLessons > 0 && completedLessons < totalLessons
                          ? 'Học tiếp lộ trình này'
                          : 'Khám phá lộ trình'}
                      </span>
                      <ArrowRight className="h-3.5 w-3.5" />
                    </Link>
                  </div>
                </div>
              </div>
            );
          })}
        </section>

        {/* Search & Level Filters */}
        <section className="mt-12">
          <div className="flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
            <h2 className="font-[var(--font-display)] text-2xl text-[var(--text-heading)] sm:text-3xl">
              Tất cả khóa học ({courses?.length ?? 0})
            </h2>

            <div className="flex flex-col gap-3 sm:flex-row sm:items-center">
              <div className="relative w-full sm:w-72">
                <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[var(--text-muted)]" />
                <input
                  type="text"
                  value={searchQuery}
                  onChange={(event) => setSearchQuery(event.target.value)}
                  placeholder="Tìm mô-đun, công nghệ..."
                  aria-label="Tìm kiếm khóa học"
                  className="cartoon-border cartoon-shadow-sm w-full rounded-full bg-[var(--bg-surface)] py-2 pl-10 pr-9 text-sm text-[var(--text-primary)] placeholder:text-[var(--text-muted)]/70 focus:outline-none focus:ring-2 focus:ring-spring-leaf"
                />
                {searchQuery && (
                  <button
                    type="button"
                    onClick={() => setSearchQuery('')}
                    aria-label="Xóa từ khóa tìm kiếm"
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-[var(--text-muted)] hover:text-[var(--text-heading)] cursor-pointer"
                  >
                    <X className="h-4 w-4" />
                  </button>
                )}
              </div>

              <div
                className="flex flex-wrap items-center gap-1.5"
                role="group"
                aria-label="Lọc theo cấp độ"
              >
                {COURSE_LEVEL_FILTERS.map((filter) => {
                  const active = selectedLevel === filter.value;
                  return (
                    <button
                      key={filter.value}
                      type="button"
                      onClick={() => setSelectedLevel(filter.value)}
                      className={`cartoon-border rounded-full px-3.5 py-1.5 text-xs font-bold transition-colors cursor-pointer ${
                        active
                          ? 'cartoon-shadow-sm bg-[var(--accent-primary)] text-[var(--accent-on-primary)]'
                          : 'bg-[var(--bg-surface)] text-[var(--text-heading)] hover:bg-[var(--bg-surface-container)]'
                      }`}
                    >
                      {filter.label}
                    </button>
                  );
                })}
              </div>
            </div>
          </div>

          {/* Courses Grid */}
          <div className="mt-7">
            {isLoading && (
              <div className="grid grid-cols-1 gap-6 md:grid-cols-2 lg:grid-cols-3">
                {Array.from({ length: 6 }).map((_, index) => (
                  <div
                    key={index}
                    className="cartoon-border h-[420px] rounded-[22px] bg-[var(--bg-surface)] animate-pulse"
                  />
                ))}
              </div>
            )}

            {isError && (
              <div className="cartoon-border cartoon-shadow flex flex-col items-center justify-center rounded-[22px] bg-[var(--bg-surface)] p-10 text-center">
                <AlertCircle className="h-10 w-10 text-rose-500" />
                <h3 className="mt-3 font-[var(--font-display)] text-xl text-[var(--text-heading)]">
                  Không kết nối được tới máy chủ Backend
                </h3>
                <p className="mt-2 max-w-md text-sm text-[var(--text-muted)]">
                  Hãy đảm bảo PostgreSQL Docker (cổng 5433) và SpringCourseBE (cổng 8080)
                  đang chạy rồi thử tải lại.
                </p>
                <button
                  type="button"
                  onClick={() => refetch()}
                  className="cartoon-btn cartoon-border cartoon-shadow-sm mt-5 rounded-full bg-[var(--accent-primary)] px-5 py-2.5 text-sm font-bold text-[var(--accent-on-primary)] cursor-pointer"
                >
                  Thử lại
                </button>
              </div>
            )}

            {!isLoading && !isError && courses && courses.length === 0 && (
              <div className="cartoon-border cartoon-shadow flex flex-col items-center justify-center rounded-[22px] bg-[var(--bg-surface)] p-10 text-center">
                <Search className="h-10 w-10 text-[var(--text-muted)]" />
                <h3 className="mt-3 font-[var(--font-display)] text-xl text-[var(--text-heading)]">
                  Không tìm thấy khóa học phù hợp
                </h3>
                <p className="mt-2 text-sm text-[var(--text-muted)]">
                  Hãy thử từ khóa khác hoặc chọn cấp độ “Tất cả”.
                </p>
                <button
                  type="button"
                  onClick={() => {
                    setSelectedLevel('ALL');
                    setSearchQuery('');
                  }}
                  className="cartoon-btn cartoon-border cartoon-shadow-sm mt-4 rounded-full bg-[var(--accent-secondary-bg)] px-4 py-2 text-xs font-bold text-[var(--accent-secondary-text)] cursor-pointer"
                >
                  Đặt lại bộ lọc
                </button>
              </div>
            )}

            {!isLoading && !isError && courses && courses.length > 0 && (
              <div className="grid grid-cols-1 gap-6 md:grid-cols-2 lg:grid-cols-3">
                {courses.map((course) => (
                  <CourseCard key={course.id} course={course} />
                ))}
              </div>
            )}
          </div>
        </section>
      </div>
    </div>
  );
}
