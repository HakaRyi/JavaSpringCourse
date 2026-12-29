import { useEffect, useRef, useState } from 'react';
import { Link, NavLink, useNavigate } from 'react-router-dom';
import {
  ArrowRight,
  LogIn,
  LogOut,
  Menu,
  Moon,
  Sun,
  UserCheck,
  UserPlus,
  X,
} from 'lucide-react';
import { useTheme } from '../../lib/theme';
import { useAuth } from '../../lib/auth';
import { useProgressSummary } from '../../features/lessons/hooks/useLessons';

export function Navbar() {
  const { theme, toggleTheme } = useTheme();
  const { user, isAuthenticated, logout } = useAuth();
  const { data: progress } = useProgressSummary();
  const navigate = useNavigate();

  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [accountMenuOpen, setAccountMenuOpen] = useState(false);
  const accountPopoverRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!accountMenuOpen) return;
    const handleClickOutside = (event: MouseEvent) => {
      if (
        accountPopoverRef.current &&
        !accountPopoverRef.current.contains(event.target as Node)
      ) {
        setAccountMenuOpen(false);
      }
    };
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        setAccountMenuOpen(false);
      }
    };
    document.addEventListener('mousedown', handleClickOutside);
    document.addEventListener('keydown', handleKeyDown);
    return () => {
      document.removeEventListener('mousedown', handleClickOutside);
      document.removeEventListener('keydown', handleKeyDown);
    };
  }, [accountMenuOpen]);

  const handleLogout = async () => {
    setAccountMenuOpen(false);
    setMobileMenuOpen(false);
    await logout();
    navigate('/');
  };

  const ctaHref = isAuthenticated
    ? progress?.nextRecommendedLessonSlug
      ? `/lessons/${progress.nextRecommendedLessonSlug}`
      : '/courses'
    : '/auth?tab=register';
  const ctaLabel = isAuthenticated
    ? progress && progress.completedLessons > 0 && progress.nextRecommendedLessonSlug
      ? 'Học tiếp'
      : 'Vào học'
    : 'Đăng ký';

  const navLinkClass = ({ isActive }: { isActive: boolean }) =>
    [
      'px-3.5 py-2 rounded-full text-sm font-semibold transition-colors whitespace-nowrap',
      isActive
        ? 'bg-[var(--accent-secondary-bg)] text-[var(--accent-secondary-text)] border-2 border-[var(--border-ink)]'
        : 'text-[var(--text-primary)] hover:bg-[var(--bg-surface-container)] border-2 border-transparent',
    ].join(' ');

  return (
    <header className="sticky top-0 z-40 border-b-2 border-[var(--border-ink)] bg-[var(--bg-page)]/95 backdrop-blur-md">
      <div className="mx-auto flex h-[74px] max-w-[1200px] items-center justify-between gap-4 px-4 sm:px-6">
        <Link
          to="/"
          className="flex items-center gap-3 shrink-0 group"
          onClick={() => setMobileMenuOpen(false)}
        >
          <img
            src="/images/cartoon_leaf_pen_logo.jpg"
            alt="Logo SpringLeaf Cartoon Academy"
            className="h-11 w-11 rounded-2xl object-cover cartoon-border cartoon-shadow-sm transition-transform group-hover:-rotate-3"
          />
          <div className="flex flex-col leading-none">
            <span className="flex items-center gap-2">
              <span className="font-[var(--font-display)] text-xl font-normal tracking-tight text-[var(--text-heading)]">
                SpringLeaf
              </span>
              <span className="hidden sm:inline-flex items-center rounded-full bg-spring-leaf px-2 py-0.5 text-[11px] font-bold text-[#181d17] border-2 border-[#241041]">
                2026
              </span>
            </span>
            <span className="mt-0.5 text-[11px] font-semibold text-[var(--text-muted)]">
              Cartoon Academy
            </span>
          </div>
        </Link>

        <nav className="hidden md:flex items-center gap-2" aria-label="Điều hướng chính">
          <NavLink to="/" end className={navLinkClass}>
            Trang chủ
          </NavLink>
          <NavLink to="/courses" className={navLinkClass}>
            Khóa học &amp; Lộ trình
          </NavLink>
          <NavLink to="/exams" className={navLinkClass}>
            Bài kiểm tra
          </NavLink>
        </nav>

        <div className="flex items-center gap-2 sm:gap-2.5">
          {/* Light / Dark Mode Toggle */}
          <button
            type="button"
            onClick={toggleTheme}
            aria-label={
              theme === 'light' ? 'Chuyển sang giao diện tối' : 'Chuyển sang giao diện sáng'
            }
            title={theme === 'light' ? 'Chế độ tối' : 'Chế độ sáng'}
            className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex h-10 w-10 items-center justify-center rounded-full bg-[var(--bg-surface)] text-[var(--text-heading)] cursor-pointer"
          >
            {theme === 'light' ? (
              <Moon className="h-[18px] w-[18px]" />
            ) : (
              <Sun className="h-[18px] w-[18px]" />
            )}
          </button>

          {isAuthenticated && user ? (
            <>
              {/* Account Menu */}
              <div className="relative" ref={accountPopoverRef}>
                <button
                  type="button"
                  onClick={() => setAccountMenuOpen((prev) => !prev)}
                  aria-expanded={accountMenuOpen}
                  aria-label="Tài khoản học viên"
                  className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex h-10 items-center gap-1.5 rounded-full bg-[var(--bg-surface)] px-3 text-xs font-semibold text-[var(--text-heading)] cursor-pointer"
                >
                  <UserCheck className="h-4 w-4 shrink-0 text-[var(--accent-primary)]" />
                  <span className="hidden sm:inline max-w-[120px] truncate">
                    {user.fullName}
                  </span>
                </button>

                {accountMenuOpen && (
                  <div
                    role="dialog"
                    aria-label="Thông tin tài khoản"
                    className="cartoon-border cartoon-shadow absolute right-0 mt-2.5 w-72 rounded-2xl bg-[var(--bg-surface)] p-4 z-50"
                  >
                    <p className="text-sm font-bold text-[var(--text-heading)] truncate">
                      {user.fullName}
                    </p>
                    <p className="text-xs text-[var(--text-muted)] truncate">{user.email}</p>
                    {user.learningGoal && (
                      <p className="mt-2 rounded-xl border border-[var(--border-subtle)] bg-[var(--bg-surface-low)] px-2.5 py-1.5 text-[11px] font-medium text-[var(--text-primary)]">
                        {user.learningGoal}
                      </p>
                    )}

                    <div className="mt-3 border-t border-[var(--border-subtle)] pt-3">
                      <button
                        type="button"
                        onClick={handleLogout}
                        className="cartoon-btn cartoon-border inline-flex w-full items-center justify-center gap-2 rounded-full bg-[var(--bg-surface-low)] px-4 py-2 text-xs font-bold text-rose-600 hover:bg-rose-50 cursor-pointer"
                      >
                        <LogOut className="h-3.5 w-3.5" />
                        <span>Đăng xuất</span>
                      </button>
                    </div>
                  </div>
                )}
              </div>

              <Link
                to={ctaHref}
                className="cartoon-btn cartoon-border cartoon-shadow-sm hidden sm:inline-flex h-10 items-center gap-1.5 rounded-full bg-[var(--accent-primary)] px-4 text-sm font-bold text-[var(--accent-on-primary)] whitespace-nowrap"
              >
                <span>{ctaLabel}</span>
                <ArrowRight className="h-4 w-4" />
              </Link>
            </>
          ) : (
            <>
              <Link
                to="/auth"
                className="cartoon-btn cartoon-border cartoon-shadow-sm hidden sm:inline-flex h-10 items-center gap-1.5 rounded-full bg-[var(--bg-surface)] px-4 text-xs font-bold text-[var(--text-heading)] whitespace-nowrap"
              >
                <LogIn className="h-3.5 w-3.5" />
                <span>Đăng nhập</span>
              </Link>
              <Link
                to={ctaHref}
                className="cartoon-btn cartoon-border cartoon-shadow-sm hidden sm:inline-flex h-10 items-center gap-1.5 rounded-full bg-[var(--accent-primary)] px-4 text-xs font-bold text-[var(--accent-on-primary)] whitespace-nowrap"
              >
                <UserPlus className="h-3.5 w-3.5" />
                <span>{ctaLabel}</span>
              </Link>
            </>
          )}

          {/* Mobile Hamburger */}
          <button
            type="button"
            onClick={() => setMobileMenuOpen((prev) => !prev)}
            aria-expanded={mobileMenuOpen}
            aria-label={mobileMenuOpen ? 'Đóng menu' : 'Mở menu'}
            className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex md:hidden h-10 w-10 items-center justify-center rounded-full bg-[var(--bg-surface)] text-[var(--text-heading)] cursor-pointer"
          >
            {mobileMenuOpen ? <X className="h-5 w-5" /> : <Menu className="h-5 w-5" />}
          </button>
        </div>
      </div>

      {/* Mobile Menu Drawer */}
      {mobileMenuOpen && (
        <div className="md:hidden border-t-2 border-[var(--border-ink)] bg-[var(--bg-surface)] px-4 py-4">
          <nav className="flex flex-col gap-2" aria-label="Menu di động">
            <NavLink
              to="/"
              end
              className={navLinkClass}
              onClick={() => setMobileMenuOpen(false)}
            >
              Trang chủ
            </NavLink>
            <NavLink
              to="/courses"
              className={navLinkClass}
              onClick={() => setMobileMenuOpen(false)}
            >
              Khóa học &amp; Lộ trình
            </NavLink>
            <NavLink
              to="/exams"
              className={navLinkClass}
              onClick={() => setMobileMenuOpen(false)}
            >
              Bài kiểm tra
            </NavLink>

            {isAuthenticated ? (
              <>
                <Link
                  to={ctaHref}
                  onClick={() => setMobileMenuOpen(false)}
                  className="cartoon-btn cartoon-border cartoon-shadow-sm mt-2 inline-flex h-11 items-center justify-center gap-2 rounded-full bg-[var(--accent-primary)] px-4 text-sm font-bold text-[var(--accent-on-primary)]"
                >
                  <span>{ctaLabel}</span>
                  <ArrowRight className="h-4 w-4" />
                </Link>
                <button
                  type="button"
                  onClick={handleLogout}
                  className="cartoon-btn cartoon-border inline-flex h-10 items-center justify-center gap-2 rounded-full bg-[var(--bg-surface-low)] px-4 text-xs font-bold text-rose-600 cursor-pointer"
                >
                  <LogOut className="h-4 w-4" />
                  <span>Đăng xuất</span>
                </button>
              </>
            ) : (
              <div className="mt-2 grid grid-cols-2 gap-2">
                <Link
                  to="/auth"
                  onClick={() => setMobileMenuOpen(false)}
                  className="cartoon-btn cartoon-border inline-flex h-10 items-center justify-center gap-1.5 rounded-full bg-[var(--bg-surface-low)] px-3 text-xs font-bold text-[var(--text-heading)]"
                >
                  <LogIn className="h-3.5 w-3.5" />
                  <span>Đăng nhập</span>
                </Link>
                <Link
                  to="/auth?tab=register"
                  onClick={() => setMobileMenuOpen(false)}
                  className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex h-10 items-center justify-center gap-1.5 rounded-full bg-[var(--accent-primary)] px-3 text-xs font-bold text-[var(--accent-on-primary)]"
                >
                  <UserPlus className="h-3.5 w-3.5" />
                  <span>Đăng ký</span>
                </Link>
              </div>
            )}
          </nav>
        </div>
      )}
    </header>
  );
}
