import { CheckCircle2, Loader2, NotebookPen, Save } from 'lucide-react';

export interface NotesFeedback {
  type: 'success' | 'error';
  text: string;
}

interface LessonNotesPanelProps {
  personalNotes: string;
  onNotesChange: (value: string) => void;
  userLabel: string;
  isCompleted: boolean;
  isPending: boolean;
  feedback: NotesFeedback | null;
  onSaveNotes: () => void;
  onToggleCompleted: () => void;
}

export function LessonNotesPanel({
  personalNotes,
  onNotesChange,
  userLabel,
  isCompleted,
  isPending,
  feedback,
  onSaveNotes,
  onToggleCompleted,
}: LessonNotesPanelProps) {
  return (
    <section className="cartoon-border cartoon-shadow rounded-[24px] bg-[var(--bg-surface)] p-6 sm:p-7">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <h2 className="flex items-center gap-2 font-[var(--font-display)] text-2xl text-[var(--text-heading)]">
          <NotebookPen className="h-6 w-6 text-[var(--accent-primary)]" />
          Ghi chú cá nhân &amp; Tiến độ học tập
        </h2>
        <span className="rounded-full border border-[var(--border-subtle)] bg-[var(--bg-surface-low)] px-3 py-1 text-xs font-semibold text-[var(--text-muted)]">
          Học viên:{' '}
          <strong className="text-[var(--text-heading)]">{userLabel}</strong>
        </span>
      </div>

      <label htmlFor="personal-notes" className="sr-only">
        Ghi chú cá nhân cho bài học
      </label>
      <textarea
        id="personal-notes"
        rows={4}
        maxLength={5000}
        value={personalNotes}
        onChange={(event) => onNotesChange(event.target.value)}
        placeholder="Ghi lại điểm bạn thấy tâm đắc, thắc mắc cần tra cứu thêm hoặc đoạn code muốn thử lại..."
        className="cartoon-border mt-4 w-full rounded-2xl bg-[var(--bg-surface-low)] p-4 text-sm leading-relaxed text-[var(--text-primary)] placeholder:text-[var(--text-muted)]/70 focus:outline-none focus:ring-2 focus:ring-spring-leaf"
      />

      <div className="mt-2 flex items-center justify-between text-[11px] font-medium text-[var(--text-muted)]">
        <span>Tối đa 5.000 ký tự — lưu trực tiếp vào cơ sở dữ liệu PostgreSQL</span>
        <span>{personalNotes.length}/5000</span>
      </div>

      {feedback && (
        <div
          role="status"
          className={`mt-4 rounded-xl border-2 px-4 py-2.5 text-sm font-semibold ${
            feedback.type === 'success'
              ? 'border-[var(--accent-primary)] bg-[var(--accent-success-soft)] text-[var(--accent-success-text)]'
              : 'border-rose-500 bg-rose-50 text-rose-700'
          }`}
        >
          {feedback.text}
        </div>
      )}

      <div className="mt-5 flex flex-wrap items-center justify-between gap-3">
        <button
          type="button"
          onClick={onSaveNotes}
          disabled={isPending}
          className="cartoon-btn cartoon-border cartoon-shadow-sm inline-flex items-center gap-2 rounded-full bg-[var(--bg-surface-low)] px-5 py-2.5 text-sm font-bold text-[var(--text-heading)] disabled:opacity-60 cursor-pointer"
        >
          {isPending ? (
            <Loader2 className="h-4 w-4 animate-spin" />
          ) : (
            <Save className="h-4 w-4" />
          )}
          <span>Lưu ghi chú</span>
        </button>

        <button
          type="button"
          onClick={onToggleCompleted}
          disabled={isPending}
          className={`cartoon-btn cartoon-border cartoon-shadow inline-flex items-center gap-2 rounded-full px-6 py-2.5 text-sm font-bold disabled:opacity-60 cursor-pointer ${
            isCompleted
              ? 'bg-[var(--accent-secondary-bg)] text-[var(--accent-secondary-text)]'
              : 'bg-[var(--accent-primary)] text-[var(--accent-on-primary)]'
          }`}
        >
          {isPending ? (
            <Loader2 className="h-4 w-4 animate-spin" />
          ) : (
            <CheckCircle2 className="h-4 w-4" />
          )}
          <span>
            {isCompleted ? 'Đã hoàn thành ✓ (Bấm để hủy)' : 'Đánh dấu hoàn thành'}
          </span>
        </button>
      </div>
    </section>
  );
}
