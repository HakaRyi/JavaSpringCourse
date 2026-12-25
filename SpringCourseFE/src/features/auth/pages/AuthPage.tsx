import { Link } from 'react-router-dom';
import { ArrowLeft } from 'lucide-react';
import { AuthForm } from '../components/AuthForm';
import { AuthMascot } from '../components/AuthMascot';
import { useAuthForm, type AuthTab } from '../hooks/useAuthForm';

interface AuthPageProps {
  defaultTab?: AuthTab;
}

export function AuthPage({ defaultTab }: AuthPageProps) {
  const form = useAuthForm(defaultTab);

  return (
    <div
      id="auth-stage"
      onMouseMove={form.handleMouseMove}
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
        <AuthMascot
          speechText={form.speechText}
          mascotCardRef={form.mascotCardRef}
          cardTilt={form.cardTilt}
          pupilOffset={form.pupilOffset}
          penOffset={form.penOffset}
          isPasswordFocused={form.isPasswordFocused}
          isPasswordVisible={form.isPasswordVisible}
        />

        <AuthForm
          isReg={form.isReg}
          fullName={form.fullName}
          setFullName={form.setFullName}
          email={form.email}
          setEmail={form.setEmail}
          password={form.password}
          setPassword={form.setPassword}
          learningGoal={form.learningGoal}
          setLearningGoal={form.setLearningGoal}
          isPasswordVisible={form.isPasswordVisible}
          submitting={form.submitting}
          errorMessage={form.errorMessage}
          successMessage={form.successMessage}
          passwordInputRef={form.passwordInputRef}
          togglePwBtnRef={form.togglePwBtnRef}
          onSwitchMode={form.switchMode}
          onTextFocus={form.handleTextFocus}
          onTextChange={form.handleTextChange}
          onPasswordFocus={form.handlePasswordFocus}
          onPasswordBlur={form.handlePasswordBlur}
          onTogglePasswordVisibility={form.handleTogglePasswordVisibility}
          onSubmit={form.handleSubmit}
        />
      </main>

      <footer className="max-w-5xl w-full mx-auto text-center text-xs font-semibold text-[#F7EDFF]">
        © 2026 SpringLeaf Academy · Bảo mật bởi Spring Security &amp; JWT
      </footer>
    </div>
  );
}
