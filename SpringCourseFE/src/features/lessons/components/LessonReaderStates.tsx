import { Link } from 'react-router-dom';
import { AlertCircle, ArrowLeft } from 'lucide-react';

export function LessonReaderSkeleton() {
  return (
    <div className="mx-auto max-w-[1280px] px-4 py-10 sm:px-6">
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
        <div className="hidden lg:block lg:col-span-3">
          <div className="cartoon-border h-96 rounded-[22px] bg-[var(--bg-surface)] animate-pulse" />
        </div>
        <div className="lg:col-span-9 space-y-5">
          <div className="cartoon-border h-40 rounded-[22px] bg-[var(--bg-surface)] animate-pulse" />
          <div className="cartoon-border h-[480px] rounded-[22px] bg-[var(--bg-surface)] animate-pulse" />
        </div>
      </div>
    </div>
  );
}

export function LessonNotFoundState() {
  return (
    <div className="mx-auto max-w-[760px] px-4 py-16 sm:px-6">
      <div className="cartoon-border cartoon-shadow flex flex-col items-center rounded-[24px] bg-[var(--bg-surface)] p-10 text-center">
        <AlertCircle className="h-12 w-12 text-rose-500" />
        <h1 className="mt-4 font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
          Không tìm thấy bài học
        </h1>
        <p className="mt-2 text-sm text-[var(--text-muted)]">
          Đường dẫn bài học có thể không hợp lệ hoặc máy chủ Backend chưa chạy.
        </p>
        <Link
          to="/courses"
          className="cartoon-btn cartoon-border cartoon-shadow-sm mt-6 inline-flex items-center gap-2 rounded-full bg-[var(--accent-primary)] px-5 py-2.5 text-sm font-bold text-[var(--accent-on-primary)]"
        >
          <ArrowLeft className="h-4 w-4" />
          Về danh sách khóa học
        </Link>
      </div>
    </div>
  );
}
