import {
  useEffect,
  useRef,
  useState,
  type FormEvent,
  type MouseEvent as ReactMouseEvent,
} from 'react';
import { isAxiosError } from 'axios';
import { Link, useLocation, useNavigate, useSearchParams } from 'react-router-dom';
import {
  AlertCircle,
  ArrowLeft,
  Eye,
  EyeOff,
  Loader2,
  Lock,
  LogIn,
  Mail,
  UserPlus,
} from 'lucide-react';
import { useAuth } from '../../../lib/auth';
import { LEARNING_GOAL_OPTIONS } from '../types';

type AuthTab = 'login' | 'register';

interface AuthPageProps {
  defaultTab?: AuthTab;
}

function getSafeRedirect(raw: string | null): string {
  if (!raw || !raw.startsWith('/') || raw.startsWith('//')) {
    return '/';
  }
  return raw;
}

function extractApiError(error: unknown, fallback: string): string {
  if (isAxiosError(error)) {
    const serverMessage = (error.response?.data as { message?: string } | undefined)?.message;
    if (serverMessage && serverMessage.trim().length > 0) {
      return serverMessage;
    }
  }
  return fallback;
}

export function AuthPage({ defaultTab }: AuthPageProps) {
  const { login, register, isAuthenticated, isBootstrapping } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const [searchParams] = useSearchParams();

  const resolvedInitialTab: AuthTab =
    defaultTab ??
    (searchParams.get('tab') === 'register' || location.pathname === '/register'
      ? 'register'
      : 'login');

  const [mode, setMode] = useState<AuthTab>(resolvedInitialTab);
  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [learningGoal, setLearningGoal] = useState<string>(LEARNING_GOAL_OPTIONS[0]);
  const [isPasswordVisible, setIsPasswordVisible] = useState(false);
  const [isPasswordFocused, setIsPasswordFocused] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);
  const [successMessage, setSuccessMessage] = useState<string | null>(null);

  const [pupilOffset, setPupilOffset] = useState({ x: 0, y: 0 });
  const [cardTilt, setCardTilt] = useState({ rot: 0, x: 0, y: 0 });
  const [penOffset, setPenOffset] = useState({ x: 0, y: 0 });
  const [speechText, setSpeechText] = useState(
    resolvedInitialTab === 'register'
      ? 'Cùng bắt đầu hành trình Spring Boot nào!'
      : 'Chào mừng bạn quay lại! Nhập email để tiếp tục học nhé.',
  );

  const mascotCardRef = useRef<HTMLDivElement>(null);
  const passwordInputRef = useRef<HTMLInputElement>(null);
  const togglePwBtnRef = useRef<HTMLButtonElement>(null);
  const redirectTimerRef = useRef<number | null>(null);

  const redirectTo = getSafeRedirect(searchParams.get('redirect'));
  const isReg = mode === 'register';

  useEffect(() => {
    setMode(resolvedInitialTab);
    setErrorMessage(null);
    setSuccessMessage(null);
    setSpeechText(
      resolvedInitialTab === 'register'
        ? 'Cùng bắt đầu hành trình Spring Boot nào!'
        : 'Chào mừng bạn quay lại! Nhập email để tiếp tục học nhé.',
    );
  }, [resolvedInitialTab]);

  useEffect(() => {
    if (!isBootstrapping && isAuthenticated && !successMessage) {
      navigate(redirectTo, { replace: true });
    }
  }, [isBootstrapping, isAuthenticated, successMessage, navigate, redirectTo]);

  useEffect(() => {
    return () => {
      if (redirectTimerRef.current !== null) {
        window.clearTimeout(redirectTimerRef.current);
      }
    };
  }, []);

  const handleMouseMove = (event: ReactMouseEvent<HTMLDivElement>) => {
    if (isPasswordFocused && !isPasswordVisible) return;
    const rect = mascotCardRef.current?.getBoundingClientRect();
    if (!rect) return;
    const cx = rect.left + rect.width / 2;
    const cy = rect.top + rect.height / 2;
    const nx = Math.max(-1, Math.min(1, (event.clientX - cx) / 420));
    const ny = Math.max(-1, Math.min(1, (event.clientY - cy) / 360));
    setPupilOffset({ x: nx * 7, y: ny * 6 });
    setCardTilt({ rot: nx * 2.5, x: nx * 4, y: ny * 4 });
  };

  const handleTextFocus = () => {
    setIsPasswordFocused(false);
    setPupilOffset({ x: 3, y: 5 });
    setSpeechText(
      isReg
        ? 'Rất vui được đồng hành cùng bạn!'
        : 'Mình đang xem bạn nhập email đây!',
    );
  };

  const handleTextChange = (
    value: string,
    setter: (next: string) => void,
  ) => {
    setter(value);
    const len = value.length;
    setPupilOffset({ x: Math.min(7, -4 + len * 0.45), y: 5 });
    setPenOffset({ x: len % 2 === 0 ? 3 : -3, y: -2 });
  };

  const handlePasswordFocus = () => {
    setIsPasswordFocused(true);
    setSpeechText(
      isPasswordVisible
        ? 'Ước gì mình không lỡ nhìn thấy...'
        : 'Mình che mắt lại ngay đây, cứ yên tâm nhập nhé!',
    );
  };

  const handlePasswordBlur = () => {
    window.setTimeout(() => {
      if (
        document.activeElement !== passwordInputRef.current &&
        document.activeElement !== togglePwBtnRef.current
      ) {
        setIsPasswordFocused(false);
      }
    }, 120);
  };

  const handleTogglePasswordVisibility = () => {
    const nextVisible = !isPasswordVisible;
    setIsPasswordVisible(nextVisible);
    setIsPasswordFocused(true);
    if (nextVisible) {
      setPupilOffset({ x: 3, y: 2 });
      setSpeechText('He hé, liếc nhẹ kiểm tra mật khẩu chút thôi!');
    } else {
      setSpeechText('Che kín lại rồi nhé!');
    }
  };

  const switchMode = (nextMode: AuthTab) => {
    setMode(nextMode);
    setErrorMessage(null);
    setSuccessMessage(null);
    setSpeechText(
      nextMode === 'register'
        ? 'Cùng bắt đầu hành trình Spring Boot nào!'
        : 'Chào mừng bạn quay lại! Nhập email để tiếp tục học nhé.',
    );
  };

  const handleSubmit = async (event: FormEvent) => {
    event.preventDefault();
    setErrorMessage(null);
    setSuccessMessage(null);
    setSubmitting(true);

    try {
      if (isReg) {
        await register({
          fullName: fullName.trim(),
          email: email.trim(),
          password,
          learningGoal,
        });
      } else {
        await login({ email: email.trim(), password });
      }

      setIsPasswordFocused(false);
      setPupilOffset({ x: 0, y: -2 });
      setSpeechText('Tuyệt vời! Sẵn sàng viết code Java thôi!');
      setSuccessMessage(
        isReg
          ? 'Tạo tài khoản thành công! Bộ bài học Spring Boot 4.2 đã sẵn sàng.'
          : 'Đăng nhập thành công! Đang chuyển bạn tới không gian bài học Spring Boot...',
      );

      redirectTimerRef.current = window.setTimeout(() => {
        navigate(redirectTo, { replace: true });
      }, 650);
    } catch (error) {
      setIsPasswordFocused(false);
      setSpeechText('Ối, kiểm tra lại thông tin giúp mình nhé!');
      setErrorMessage(
        extractApiError(
          error,
          isReg
            ? 'Không thể đăng ký tài khoản. Vui lòng kiểm tra lại thông tin.'
            : 'Email hoặc mật khẩu không chính xác.',
        ),
      );
    } finally {
      setSubmitting(false);
    }
  };

  const handLeftTransform = !isPasswordFocused
    ? 'translate(0px, 68px)'
    : 'translate(0px, 0px)';
  const handRightTransform = !isPasswordFocused
    ? 'translate(0px, 68px)'
    : isPasswordVisible
      ? 'translate(10px, 34px)'
      : 'translate(0px, 0px)';
  const pupilTransform = `translate(${pupilOffset.x.toFixed(1)}px, ${pupilOffset.y.toFixed(1)}px)`;

  return (
    <div
      id="auth-stage"
      onMouseMove={handleMouseMove}
      className="min-h-screen flex flex-col justify-between bg-[#241041] p-6 text-[#F7EDFF] font-[var(--font-sans)] antialiased"
    >
      {/* Minimal Top Return Link */}
      <header className="max-w-5xl w-full mx-auto flex items-center justify-between gap-4">
        <Link
          to="/"
          className="inline-flex items-center gap-2.5 px-4 py-2 rounded-full bg-[#392757] text-[#F7EDFF] border-2 border-[#6DB33F] text-sm font-semibold transition-transform duration-100 hover:-translate-y-0.5"
        >
          <ArrowLeft className="h-4 w-4" aria-hidden="true" />
          <span>Về trang chủ SpringLeaf</span>
        </Link>
        <span className="hidden sm:inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-[#392757] border-2 border-[#6DB33F] text-xs font-semibold text-[#6DB33F]">
          <span className="w-2 h-2 rounded-full bg-[#6DB33F]" />
          <span>Spring Boot 4.2 · Java 21</span>
        </span>
      </header>

      {/* Centered Interactive Auth Container */}
      <main className="max-w-5xl w-full mx-auto my-8 grid grid-cols-1 lg:grid-cols-12 gap-8 items-center">
        {/* Left 5 cols: Interactive Cartoon Mascot Stage */}
        <section className="lg:col-span-5 flex flex-col items-center gap-5 text-center">
          {/* Speech Bubble */}
          <div
            id="mascot-speech"
            className="px-5 py-3 rounded-[20px] bg-white text-[#241041] border-2 border-[#241041] shadow-[4px_4px_0px_#6DB33F] max-w-xs transition-transform duration-100"
          >
            <p className="text-base font-semibold leading-snug text-[#241041]">
              {speechText}
            </p>
          </div>

          {/* Animated Cartoon Spring-Leaf Pen Mascot */}
          <div
            ref={mascotCardRef}
            style={{
              transform: `rotate(${cardTilt.rot.toFixed(2)}deg) translate(${cardTilt.x.toFixed(1)}px, ${cardTilt.y.toFixed(1)}px)`,
            }}
            className="mascot-tilt w-72 h-72 rounded-[20px] bg-[#392757] border-2 border-[#6DB33F] shadow-[4px_4px_0px_#6DB33F] flex items-center justify-center p-4"
          >
            <svg
              viewBox="0 0 260 260"
              className="w-full h-full"
              role="img"
              aria-label="Linh vật chiếc lá SpringLeaf tương tác theo chuột và bàn phím"
            >
              {/* Floating Code Sparkles */}
              <g className="mascot-part">
                <circle
                  cx="38"
                  cy="54"
                  r="6"
                  fill="#6DB33F"
                  stroke="#241041"
                  strokeWidth="3"
                />
                <rect
                  x="208"
                  y="46"
                  width="14"
                  height="14"
                  rx="4"
                  fill="#F59E0B"
                  stroke="#241041"
                  strokeWidth="3"
                />
                <path
                  d="M 218 196 L 228 206 L 218 216"
                  fill="none"
                  stroke="#6DB33F"
                  strokeWidth="4"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                />
                <path
                  d="M 42 196 L 32 206 L 42 216"
                  fill="none"
                  stroke="#ECDCFF"
                  strokeWidth="4"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                />
              </g>

              {/* Mascot Body (Spring Leaf Character) */}
              <g className="mascot-part">
                {/* Leaf Stem / Pen Tip Crown */}
                <path
                  d="M 130 22 C 142 36, 142 52, 130 62 C 118 52, 118 36, 130 22 Z"
                  fill="#6DB33F"
                  stroke="#241041"
                  strokeWidth="4"
                />
                {/* Main Rounded Leaf Head */}
                <rect
                  x="52"
                  y="54"
                  width="156"
                  height="146"
                  rx="68"
                  fill="#6DB33F"
                  stroke="#241041"
                  strokeWidth="5"
                />
                {/* Inner Leaf Highlight */}
                <path
                  d="M 74 84 C 82 68, 102 64, 118 66"
                  fill="none"
                  stroke="#99F89B"
                  strokeWidth="5"
                  strokeLinecap="round"
                />

                {/* Left Eye */}
                <circle
                  cx="98"
                  cy="118"
                  r="22"
                  fill="#FFFFFF"
                  stroke="#241041"
                  strokeWidth="4"
                />
                <g
                  className="mascot-pupil"
                  style={{ transform: pupilTransform }}
                >
                  <circle cx="98" cy="118" r="10" fill="#241041" />
                  <circle cx="102" cy="114" r="3.5" fill="#FFFFFF" />
                </g>

                {/* Right Eye */}
                <circle
                  cx="162"
                  cy="118"
                  r="22"
                  fill="#FFFFFF"
                  stroke="#241041"
                  strokeWidth="4"
                />
                <g
                  className="mascot-pupil"
                  style={{ transform: pupilTransform }}
                >
                  <circle cx="162" cy="118" r="10" fill="#241041" />
                  <circle cx="166" cy="114" r="3.5" fill="#FFFFFF" />
                </g>

                {/* Cheeks */}
                <ellipse
                  cx="74"
                  cy="144"
                  rx="9"
                  ry="5"
                  fill="#FFB1C4"
                  opacity="0.85"
                />
                <ellipse
                  cx="186"
                  cy="144"
                  rx="9"
                  ry="5"
                  fill="#FFB1C4"
                  opacity="0.85"
                />

                {/* Mouth */}
                <path
                  className="mascot-part"
                  d="M 114 152 Q 130 166 146 152"
                  fill="none"
                  stroke="#241041"
                  strokeWidth="5"
                  strokeLinecap="round"
                />
              </g>

              {/* Left Hand */}
              <g
                className="mascot-part"
                style={{ transform: handLeftTransform }}
              >
                <rect
                  x="70"
                  y="102"
                  width="46"
                  height="36"
                  rx="18"
                  fill="#ECDCFF"
                  stroke="#241041"
                  strokeWidth="4"
                />
                <line
                  x1="84"
                  y1="104"
                  x2="84"
                  y2="116"
                  stroke="#241041"
                  strokeWidth="3"
                  strokeLinecap="round"
                />
                <line
                  x1="96"
                  y1="104"
                  x2="96"
                  y2="116"
                  stroke="#241041"
                  strokeWidth="3"
                  strokeLinecap="round"
                />
              </g>

              {/* Right Hand */}
              <g
                className="mascot-part"
                style={{ transform: handRightTransform }}
              >
                <rect
                  x="144"
                  y="102"
                  width="46"
                  height="36"
                  rx="18"
                  fill="#ECDCFF"
                  stroke="#241041"
                  strokeWidth="4"
                />
                <line
                  x1="164"
                  y1="104"
                  x2="164"
                  y2="116"
                  stroke="#241041"
                  strokeWidth="3"
                  strokeLinecap="round"
                />
                <line
                  x1="176"
                  y1="104"
                  x2="176"
                  y2="116"
                  stroke="#241041"
                  strokeWidth="3"
                  strokeLinecap="round"
                />
              </g>

              {/* Leaf Pen Held at Bottom */}
              <g
                className="mascot-part"
                style={{
                  transform: `translate(${penOffset.x}px, ${penOffset.y}px)`,
                }}
              >
                <rect
                  x="92"
                  y="210"
                  width="76"
                  height="18"
                  rx="9"
                  fill="#241041"
                  stroke="#FFFFFF"
                  strokeWidth="2"
                />
                <polygon
                  points="168,210 192,219 168,228"
                  fill="#F59E0B"
                  stroke="#241041"
                  strokeWidth="3"
                />
              </g>
            </svg>
          </div>

          <p className="text-[15px] leading-relaxed text-[#F7EDFF] max-w-xs">
            Lia chuột hoặc nhập tài khoản, mật khẩu để xem linh vật SpringLeaf
            phản ứng theo thời gian thực!
          </p>
        </section>

        {/* Right 7 cols: Auth Card (Login / Register) */}
        <section className="lg:col-span-7 p-6 sm:p-8 rounded-[20px] bg-white text-[#241041] border-2 border-[#241041] shadow-[6px_6px_0px_#241041] flex flex-col gap-6">
          {/* Mode Switcher Tabs */}
          <div
            className="grid grid-cols-2 gap-3 p-1.5 rounded-full bg-[#EAF0E5] border-2 border-[#241041]"
            role="tablist"
            aria-label="Chế độ tài khoản"
          >
            <button
              type="button"
              role="tab"
              aria-selected={!isReg}
              onClick={() => switchMode('login')}
              className={`py-2.5 px-4 rounded-full text-sm font-semibold border-2 transition-transform duration-100 cursor-pointer ${
                !isReg
                  ? 'bg-[#006B22] text-white border-[#241041]'
                  : 'bg-[#EAF0E5] text-[#241041] border-[#EAF0E5]'
              }`}
            >
              Đăng nhập
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={isReg}
              onClick={() => switchMode('register')}
              className={`py-2.5 px-4 rounded-full text-sm font-semibold border-2 transition-transform duration-100 cursor-pointer ${
                isReg
                  ? 'bg-[#006B22] text-white border-[#241041]'
                  : 'bg-[#EAF0E5] text-[#241041] border-[#EAF0E5]'
              }`}
            >
              Đăng ký tài khoản
            </button>
          </div>

          <div className="flex flex-col gap-1">
            <h1 className="font-[var(--font-display)] text-[28px] md:text-2xl leading-tight text-[#241041]">
              {isReg
                ? 'Tạo tài khoản SpringLeaf mới'
                : 'Đăng nhập vào lớp học SpringLeaf'}
            </h1>
            <p className="text-[15px] leading-relaxed text-[#3F493D]">
              {isReg
                ? 'Bắt đầu học Java Spring Boot 4.2 và lưu tiến độ bài học của bạn.'
                : 'Tiếp tục lộ trình Java Spring Boot và theo dõi tiến độ bài học của bạn.'}
            </p>
          </div>

          <form onSubmit={handleSubmit} className="flex flex-col gap-4">
            {/* Name Field (Register Mode) */}
            {isReg && (
              <label className="flex flex-col gap-1.5">
                <span className="text-sm font-semibold text-[#241041]">
                  Họ và tên
                </span>
                <input
                  type="text"
                  required
                  maxLength={150}
                  value={fullName}
                  onFocus={handleTextFocus}
                  onChange={(event) =>
                    handleTextChange(event.target.value, setFullName)
                  }
                  placeholder="Nguyễn Minh Tuấn"
                  autoComplete="name"
                  className="w-full px-4 py-3 rounded-[16px] bg-white text-[#181D17] border-2 border-[#241041] focus:border-[#006B22] focus:outline-none focus:ring-2 focus:ring-[#6DB33F] text-[15px]"
                />
              </label>
            )}

            {/* Email Field */}
            <label className="flex flex-col gap-1.5">
              <span className="text-sm font-semibold text-[#241041]">
                Email học viên
              </span>
              <div className="relative flex items-center">
                <Mail
                  className="h-5 w-5 absolute left-3.5 text-[#241041] pointer-events-none"
                  aria-hidden="true"
                />
                <input
                  type="email"
                  required
                  maxLength={255}
                  value={email}
                  onFocus={handleTextFocus}
                  onChange={(event) =>
                    handleTextChange(event.target.value, setEmail)
                  }
                  placeholder="tuan.dev@gmail.com"
                  inputMode="email"
                  autoComplete="email"
                  className="w-full pl-11 pr-4 py-3 rounded-[16px] bg-white text-[#181D17] border-2 border-[#241041] focus:border-[#006B22] focus:outline-none focus:ring-2 focus:ring-[#6DB33F] text-[15px]"
                />
              </div>
            </label>

            {/* Password Field with Reveal Toggle */}
            <label className="flex flex-col gap-1.5">
              <span className="text-sm font-semibold text-[#241041]">
                Mật khẩu
              </span>
              <div className="relative flex items-center">
                <Lock
                  className="h-5 w-5 absolute left-3.5 text-[#241041] pointer-events-none"
                  aria-hidden="true"
                />
                <input
                  ref={passwordInputRef}
                  type={isPasswordVisible ? 'text' : 'password'}
                  required
                  minLength={isReg ? 6 : 1}
                  maxLength={100}
                  value={password}
                  onFocus={handlePasswordFocus}
                  onBlur={handlePasswordBlur}
                  onChange={(event) => setPassword(event.target.value)}
                  placeholder={
                    isReg ? 'Tối thiểu 6 ký tự' : 'Nhập mật khẩu của bạn'
                  }
                  autoComplete={isReg ? 'new-password' : 'current-password'}
                  className="w-full pl-11 pr-12 py-3 rounded-[16px] bg-white text-[#181D17] border-2 border-[#241041] focus:border-[#006B22] focus:outline-none focus:ring-2 focus:ring-[#6DB33F] text-[15px]"
                />
                <button
                  ref={togglePwBtnRef}
                  type="button"
                  onClick={handleTogglePasswordVisibility}
                  aria-label="Hiện hoặc ẩn mật khẩu"
                  className="absolute right-3 p-1 rounded-lg text-[#241041] hover:text-[#006B22] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#6DB33F] cursor-pointer"
                >
                  {isPasswordVisible ? (
                    <EyeOff className="h-5 w-5" />
                  ) : (
                    <Eye className="h-5 w-5" />
                  )}
                </button>
              </div>
            </label>

            {/* Goal Select (Register Mode) */}
            {isReg && (
              <label className="flex flex-col gap-1.5">
                <span className="text-sm font-semibold text-[#241041]">
                  Mục tiêu học tập
                </span>
                <select
                  value={learningGoal}
                  onChange={(event) => setLearningGoal(event.target.value)}
                  className="w-full px-4 py-3 rounded-[16px] bg-white text-[#181D17] border-2 border-[#241041] focus:border-[#006B22] focus:outline-none focus:ring-2 focus:ring-[#6DB33F] text-[15px]"
                >
                  {LEARNING_GOAL_OPTIONS.map((option) => (
                    <option key={option} value={option}>
                      {option}
                    </option>
                  ))}
                </select>
              </label>
            )}

            {/* Primary Submit CTA */}
            <button
              type="submit"
              disabled={submitting}
              className="cartoon-btn w-full mt-2 inline-flex items-center justify-center gap-2 px-6 py-3.5 rounded-full bg-[#006B22] text-white border-2 border-[#241041] shadow-[4px_4px_0px_#241041] text-sm font-semibold disabled:opacity-60 cursor-pointer"
            >
              {submitting ? (
                <Loader2 className="h-5 w-5 animate-spin" aria-hidden="true" />
              ) : isReg ? (
                <UserPlus className="h-5 w-5" aria-hidden="true" />
              ) : (
                <LogIn className="h-5 w-5" aria-hidden="true" />
              )}
              <span>
                {submitting
                  ? 'Đang xử lý...'
                  : isReg
                    ? 'Tạo tài khoản miễn phí'
                    : 'Đăng nhập ngay'}
              </span>
            </button>

            {errorMessage && (
              <div
                role="alert"
                className="flex items-start gap-2.5 p-4 rounded-[16px] bg-[#FFDAD6] text-[#93000A] border-2 border-[#241041] text-sm font-semibold"
              >
                <AlertCircle className="h-5 w-5 shrink-0 mt-0.5" />
                <span>{errorMessage}</span>
              </div>
            )}

            {successMessage && (
              <div
                role="status"
                className="p-4 rounded-[16px] bg-[#ECDCFF] text-[#241041] border-2 border-[#241041] text-[15px] font-semibold"
              >
                {successMessage}
              </div>
            )}
          </form>
        </section>
      </main>

      <footer className="max-w-5xl w-full mx-auto text-center text-xs font-semibold text-[#F7EDFF]">
        © 2026 SpringLeaf Academy · Bảo mật bởi Spring Security &amp; JWT
      </footer>
    </div>
  );
}
