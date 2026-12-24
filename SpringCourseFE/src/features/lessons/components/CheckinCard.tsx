import { useState } from 'react';
import { ChevronDown, Eye, EyeOff, HelpCircle, Lightbulb } from 'lucide-react';
import { CHECKIN_TYPE_META, type LessonCheckin } from '../types';

interface CheckinCardProps {
  checkin: LessonCheckin;
}

export function CheckinCard({ checkin }: CheckinCardProps) {
  const [showHint, setShowHint] = useState(false);
  const [showAnswer, setShowAnswer] = useState(false);
  const meta = CHECKIN_TYPE_META[checkin.questionType];

  return (
    <article className="cartoon-border cartoon-shadow-sm rounded-2xl bg-[var(--bg-surface)] p-5">
      <div className="flex flex-wrap items-center gap-2">
        <span className="inline-flex items-center rounded-full border-2 border-[#241041] bg-[#241041] px-2.5 py-0.5 text-[11px] font-bold text-[#f7edff]">
          Check-in #{checkin.questionOrder}
        </span>
        <span
          className={`cartoon-border inline-flex items-center rounded-full px-2.5 py-0.5 text-[11px] font-bold ${meta.badgeClassName}`}
        >
          {meta.label}
        </span>
        <span className="text-xs font-medium text-[var(--text-muted)]">
          {meta.description}
        </span>
      </div>

      <p className="mt-3.5 text-[15px] font-semibold leading-relaxed text-[var(--text-heading)]">
        {checkin.question}
      </p>

      <div className="mt-4 flex flex-wrap gap-2.5">
        {checkin.hint && (
          <button
            type="button"
            onClick={() => setShowHint((prev) => !prev)}
            aria-expanded={showHint}
            className="cartoon-btn cartoon-border inline-flex items-center gap-1.5 rounded-full bg-[var(--accent-warning-bg)] px-3.5 py-1.5 text-xs font-bold text-[var(--accent-warning-text)] cursor-pointer"
          >
            <Lightbulb className="h-3.5 w-3.5" />
            <span>{showHint ? 'Ẩn gợi ý' : 'Xem gợi ý'}</span>
            <ChevronDown
              className={`h-3.5 w-3.5 transition-transform ${showHint ? 'rotate-180' : ''}`}
            />
          </button>
        )}

        <button
          type="button"
          onClick={() => setShowAnswer((prev) => !prev)}
          aria-expanded={showAnswer}
          className="cartoon-btn cartoon-border inline-flex items-center gap-1.5 rounded-full bg-[var(--accent-success-soft)] px-3.5 py-1.5 text-xs font-bold text-[var(--accent-success-text)] cursor-pointer"
        >
          {showAnswer ? (
            <EyeOff className="h-3.5 w-3.5" />
          ) : (
            <Eye className="h-3.5 w-3.5" />
          )}
          <span>{showAnswer ? 'Ẩn đáp án' : 'Xem đáp án & giải thích'}</span>
        </button>
      </div>

      {showHint && checkin.hint && (
        <div className="mt-3.5 rounded-xl border-2 border-dashed border-amber-500/60 bg-[var(--accent-warning-bg)]/50 p-3.5 text-sm leading-relaxed text-[var(--text-primary)]">
          <p className="mb-1 flex items-center gap-1.5 text-xs font-bold uppercase tracking-wide text-[var(--accent-warning-text)]">
            <HelpCircle className="h-3.5 w-3.5" />
            Gợi ý tư duy
          </p>
          <p>{checkin.hint}</p>
        </div>
      )}

      {showAnswer && (
        <div className="mt-3.5 rounded-xl border-2 border-[var(--accent-primary)] bg-[var(--accent-success-soft)]/60 p-4 text-sm leading-relaxed text-[var(--text-primary)]">
          <p className="mb-1 text-xs font-bold uppercase tracking-wide text-[var(--accent-success-text)]">
            Đáp án &amp; giải thích
          </p>
          <p>{checkin.answer}</p>
        </div>
      )}
    </article>
  );
}
