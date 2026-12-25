import {
  useEffect,
  useRef,
  useState,
  type FormEvent,
  type MouseEvent as ReactMouseEvent,
} from 'react';
import { useLocation, useNavigate, useSearchParams } from 'react-router-dom';
import { extractApiError } from '../../../lib/api';
import { useAuth } from '../../../lib/auth';
import { LEARNING_GOAL_OPTIONS } from '../types';

export type AuthTab = 'login' | 'register';

interface Offset {
  x: number;
  y: number;
}

interface CardTilt extends Offset {
  rot: number;
}

function getSafeRedirect(raw: string | null): string {
  if (!raw || !raw.startsWith('/') || raw.startsWith('//')) {
    return '/';
  }
  return raw;
}

function getInitialSpeech(tab: AuthTab): string {
  return tab === 'register'
    ? 'Cùng bắt đầu hành trình Spring Boot nào!'
    : 'Chào mừng bạn quay lại! Nhập email để tiếp tục học nhé.';
}

export function useAuthForm(defaultTab?: AuthTab) {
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

  const [pupilOffset, setPupilOffset] = useState<Offset>({ x: 0, y: 0 });
  const [cardTilt, setCardTilt] = useState<CardTilt>({ rot: 0, x: 0, y: 0 });
  const [penOffset, setPenOffset] = useState<Offset>({ x: 0, y: 0 });
  const [speechText, setSpeechText] = useState(() => getInitialSpeech(resolvedInitialTab));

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
    setSpeechText(getInitialSpeech(resolvedInitialTab));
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

  const handleTextChange = (value: string, setter: (next: string) => void) => {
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
    setSpeechText(getInitialSpeech(nextMode));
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

  return {
    isReg,
    fullName,
    setFullName,
    email,
    setEmail,
    password,
    setPassword,
    learningGoal,
    setLearningGoal,
    isPasswordVisible,
    isPasswordFocused,
    submitting,
    errorMessage,
    successMessage,
    pupilOffset,
    cardTilt,
    penOffset,
    speechText,
    mascotCardRef,
    passwordInputRef,
    togglePwBtnRef,
    handleMouseMove,
    handleTextFocus,
    handleTextChange,
    handlePasswordFocus,
    handlePasswordBlur,
    handleTogglePasswordVisibility,
    switchMode,
    handleSubmit,
  };
}
