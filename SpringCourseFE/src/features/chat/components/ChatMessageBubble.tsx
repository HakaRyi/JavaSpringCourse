import { useState, type ReactNode } from 'react';
import ReactMarkdown from 'react-markdown';
import remarkGfm from 'remark-gfm';
import { Highlight, themes } from 'prism-react-renderer';
import { BookmarkPlus, Check, Copy, Loader2, Sparkles } from 'lucide-react';
import type { ChatMessage } from '../types';

function normalizeLanguage(lang: string): string {
  const lower = lang.toLowerCase();
  if (lower === 'yml') return 'yaml';
  if (lower === 'sh' || lower === 'shell' || lower === 'console') return 'bash';
  if (lower === 'xml' || lower === 'html') return 'markup';
  if (lower === 'http' || lower === 'text' || lower === 'txt') return 'markdown';
  return lower || 'java';
}

function CompactCodeBlock({ language, code }: { language: string; code: string }) {
  const [copied, setCopied] = useState(false);
  const displayLang = language || 'code';
  const prismLang = normalizeLanguage(displayLang);

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(code);
      setCopied(true);
      setTimeout(() => setCopied(false), 1600);
    } catch {
      setCopied(false);
    }
  };

  return (
    <div className="my-2.5 overflow-hidden rounded-xl border border-[var(--border-ink)] bg-[#150b26]">
      <div className="flex items-center justify-between border-b border-[#513d6f] bg-[#241041] px-2.5 py-1">
        <span className="font-[var(--font-mono)] text-[10px] font-semibold uppercase tracking-wider text-[#d4bcf7]">
          {displayLang}
        </span>
        <button
          type="button"
          onClick={handleCopy}
          className="inline-flex items-center gap-1 rounded-full bg-[#392757] px-2 py-0.5 text-[10px] font-semibold text-[#f7edff] transition-colors hover:bg-spring-leaf hover:text-[#181d17] cursor-pointer"
        >
          {copied ? <Check className="h-3 w-3" /> : <Copy className="h-3 w-3" />}
          <span>{copied ? 'Đã chép' : 'Copy'}</span>
        </button>
      </div>
      <Highlight theme={themes.dracula} code={code} language={prismLang}>
        {({ className, style, tokens, getLineProps, getTokenProps }) => (
          <pre
            className={`${className} plum-scroll overflow-x-auto p-2.5 text-[12px] leading-5`}
            style={{ ...style, background: 'transparent', margin: 0 }}
          >
            {tokens.map((line, i) => (
              <div key={i} {...getLineProps({ line })}>
                {line.map((token, key) => (
                  <span key={key} {...getTokenProps({ token })} />
                ))}
              </div>
            ))}
          </pre>
        )}
      </Highlight>
    </div>
  );
}

interface ChatMessageBubbleProps {
  message: ChatMessage;
  canSaveToNote: boolean;
  isSavingNote?: boolean;
  noteSaved?: boolean;
  onSaveToNote?: (content: string) => void;
  isPendingPlaceholder?: boolean;
}

export function ChatMessageBubble({
  message,
  canSaveToNote,
  isSavingNote = false,
  noteSaved = false,
  onSaveToNote,
  isPendingPlaceholder = false,
}: ChatMessageBubbleProps) {
  const [copied, setCopied] = useState(false);
  const isUser = message.role === 'USER';

  const handleCopyMessage = async () => {
    try {
      await navigator.clipboard.writeText(message.content);
      setCopied(true);
      setTimeout(() => setCopied(false), 1600);
    } catch {
      setCopied(false);
    }
  };

  if (isUser) {
    return (
      <div className="flex justify-end">
        <div
          className={`max-w-[85%] rounded-2xl rounded-br-sm border-2 border-[var(--border-ink)] bg-[var(--accent-primary)] px-3.5 py-2.5 text-sm leading-relaxed text-[var(--accent-on-primary)] shadow-[2px_2px_0px_var(--shadow-ink)] ${
            isPendingPlaceholder ? 'opacity-80' : ''
          }`}
        >
          <p className="whitespace-pre-wrap break-words">{message.content}</p>
        </div>
      </div>
    );
  }

  return (
    <div className="flex items-start gap-2">
      <div
        className="mt-0.5 flex h-7 w-7 shrink-0 items-center justify-center rounded-full border-2 border-[var(--border-ink)] bg-[#241041] text-spring-leaf"
        aria-hidden="true"
      >
        <Sparkles className="h-3.5 w-3.5" />
      </div>

      <div className="min-w-0 max-w-[88%] rounded-2xl rounded-tl-sm border-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)] px-3.5 py-2.5 text-[13px] leading-relaxed text-[var(--text-primary)] shadow-[2px_2px_0px_var(--shadow-ink)]">
        <div className="chat-prose break-words">
          <ReactMarkdown
            remarkPlugins={[remarkGfm]}
            components={{
              p: ({ children }: { children?: ReactNode }) => (
                <p className="my-1.5 first:mt-0 last:mb-0">{children}</p>
              ),
              ul: ({ children }: { children?: ReactNode }) => (
                <ul className="my-1.5 list-disc space-y-1 pl-4 marker:text-[var(--accent-primary)]">
                  {children}
                </ul>
              ),
              ol: ({ children }: { children?: ReactNode }) => (
                <ol className="my-1.5 list-decimal space-y-1 pl-4 marker:font-bold marker:text-[var(--accent-primary)]">
                  {children}
                </ol>
              ),
              li: ({ children }: { children?: ReactNode }) => (
                <li className="pl-0.5">{children}</li>
              ),
              h1: ({ children }: { children?: ReactNode }) => (
                <p className="mt-2.5 mb-1 font-[var(--font-display)] text-sm font-bold text-[var(--text-heading)] first:mt-0">
                  {children}
                </p>
              ),
              h2: ({ children }: { children?: ReactNode }) => (
                <p className="mt-2.5 mb-1 font-[var(--font-display)] text-sm font-bold text-[var(--text-heading)] first:mt-0">
                  {children}
                </p>
              ),
              h3: ({ children }: { children?: ReactNode }) => (
                <p className="mt-2 mb-1 text-[13px] font-bold text-[var(--text-heading)] first:mt-0">
                  {children}
                </p>
              ),
              strong: ({ children }: { children?: ReactNode }) => (
                <strong className="font-bold text-[var(--text-heading)]">{children}</strong>
              ),
              blockquote: ({ children }: { children?: ReactNode }) => (
                <blockquote className="my-2 border-l-3 border-spring-leaf bg-[var(--bg-surface)] px-2.5 py-1.5 text-xs italic">
                  {children}
                </blockquote>
              ),
              code: ({ className, children, ...props }) => {
                const match = /language-(\w+)/.exec(className || '');
                const text = String(children).replace(/\n$/, '');
                const isBlock = Boolean(match) || text.includes('\n');
                if (isBlock) {
                  return <CompactCodeBlock language={match?.[1] ?? ''} code={text} />;
                }
                return (
                  <code
                    className="rounded border border-[var(--border-subtle)] bg-[var(--bg-surface-container)] px-1 py-0.5 font-[var(--font-mono)] text-[11.5px] font-medium text-[var(--text-heading)]"
                    {...props}
                  >
                    {children}
                  </code>
                );
              },
              pre: ({ children }: { children?: ReactNode }) => <>{children}</>,
            }}
          >
            {message.content}
          </ReactMarkdown>
        </div>

        <div className="mt-2.5 flex flex-wrap items-center gap-1.5 border-t border-[var(--border-subtle)] pt-2">
          <button
            type="button"
            onClick={handleCopyMessage}
            className="inline-flex items-center gap-1 rounded-full border border-[var(--border-subtle)] bg-[var(--bg-surface)] px-2.5 py-1 text-[11px] font-semibold text-[var(--text-muted)] transition-colors hover:border-[var(--border-ink)] hover:text-[var(--text-heading)] cursor-pointer"
          >
            {copied ? (
              <>
                <Check className="h-3 w-3 text-[var(--accent-primary)]" />
                <span>Đã chép</span>
              </>
            ) : (
              <>
                <Copy className="h-3 w-3" />
                <span>Copy</span>
              </>
            )}
          </button>

          {canSaveToNote && onSaveToNote && (
            <button
              type="button"
              onClick={() => onSaveToNote(message.content)}
              disabled={isSavingNote || noteSaved}
              className={`inline-flex items-center gap-1 rounded-full border px-2.5 py-1 text-[11px] font-bold transition-colors disabled:opacity-80 cursor-pointer ${
                noteSaved
                  ? 'border-[var(--accent-primary)] bg-[var(--accent-success-soft)] text-[var(--accent-success-text)]'
                  : 'border-[var(--border-ink)] bg-[var(--accent-secondary-bg)] text-[var(--accent-secondary-text)] hover:bg-[var(--accent-primary)] hover:text-[var(--accent-on-primary)]'
              }`}
            >
              {isSavingNote ? (
                <Loader2 className="h-3 w-3 animate-spin" />
              ) : noteSaved ? (
                <Check className="h-3 w-3" />
              ) : (
                <BookmarkPlus className="h-3 w-3" />
              )}
              <span>
                {noteSaved ? 'Đã lưu vào ghi chú ✓' : 'Lưu vào ghi chú'}
              </span>
            </button>
          )}
        </div>
      </div>
    </div>
  );
}
