import type { FormEvent, RefObject } from 'react';
import {
  AlertCircle,
  Eye,
  EyeOff,
  Loader2,
  Lock,
  LogIn,
  Mail,
  UserPlus,
} from 'lucide-react';
import type { AuthTab } from '../hooks/useAuthForm';
import { LEARNING_GOAL_OPTIONS } from '../types';

interface AuthFormProps {
  isReg: boolean;
  fullName: string;
  setFullName: (value: string) => void;
  email: string;
  setEmail: (value: string) => void;
  password: string;
  setPassword: (value: string) => void;
  learningGoal: string;
  setLearningGoal: (value: string) => void;
  isPasswordVisible: boolean;
  submitting: boolean;
  errorMessage: string | null;
  successMessage: string | null;
  passwordInputRef: RefObject<HTMLInputElement | null>;
  togglePwBtnRef: RefObject<HTMLButtonElement | null>;
  onSwitchMode: (mode: AuthTab) => void;
  onTextFocus: () => void;
  onTextChange: (value: string, setter: (next: string) => void) => void;
  onPasswordFocus: () => void;
  onPasswordBlur: () => void;
  onTogglePasswordVisibility: () => void;
  onSubmit: (event: FormEvent) => void;
}

export function AuthForm({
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
  submitting,
  errorMessage,
  successMessage,
  passwordInputRef,
  togglePwBtnRef,
  onSwitchMode,
  onTextFocus,
  onTextChange,
  onPasswordFocus,
  onPasswordBlur,
  onTogglePasswordVisibility,
  onSubmit,
}: AuthFormProps) {
  return (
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
          onClick={() => onSwitchMode('login')}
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
          onClick={() => onSwitchMode('register')}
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

      <form onSubmit={onSubmit} className="flex flex-col gap-4">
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
              onFocus={onTextFocus}
              onChange={(event) => onTextChange(event.target.value, setFullName)}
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
              onFocus={onTextFocus}
              onChange={(event) => onTextChange(event.target.value, setEmail)}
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
              onFocus={onPasswordFocus}
              onBlur={onPasswordBlur}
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
              onClick={onTogglePasswordVisibility}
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
  );
}
