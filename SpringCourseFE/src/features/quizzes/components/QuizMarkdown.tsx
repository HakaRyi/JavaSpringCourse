import type { ReactNode } from 'react';
import ReactMarkdown from 'react-markdown';
import remarkGfm from 'remark-gfm';
import { Highlight, themes } from 'prism-react-renderer';

interface QuizMarkdownProps {
  content: string;
  compact?: boolean;
}

function normalizeLanguage(lang: string): string {
  const lower = lang.toLowerCase();
  if (lower === 'yml') return 'yaml';
  if (lower === 'sh' || lower === 'shell' || lower === 'console') return 'bash';
  if (lower === 'xml' || lower === 'html') return 'markup';
  if (lower === 'http' || lower === 'text' || lower === 'txt') return 'markdown';
  return lower || 'java';
}

export function QuizMarkdown({ content, compact = false }: QuizMarkdownProps) {
  return (
    <div
      className={`${compact ? 'text-sm leading-relaxed' : 'text-[15px] leading-relaxed'} quiz-markdown`}
    >
      <ReactMarkdown
        remarkPlugins={[remarkGfm]}
        components={{
          p: ({ children }: { children?: ReactNode }) => (
            <p className="mb-2 last:mb-0">{children}</p>
          ),
          strong: ({ children }: { children?: ReactNode }) => (
            <strong className="font-bold text-[var(--text-heading)]">{children}</strong>
          ),
          code: ({
            className,
            children,
          }: {
            className?: string;
            children?: ReactNode;
          }) => {
            const match = /language-(\w+)/.exec(className || '');
            const text = String(children ?? '').replace(/\n$/, '');
            if (match) {
              return (
                <div className="my-2.5 overflow-hidden rounded-xl border-2 border-[var(--border-ink)] bg-[#150b26]">
                  <div className="border-b border-[#513d6f] bg-[#241041] px-3 py-1 font-[var(--font-mono)] text-[10px] font-semibold uppercase tracking-wider text-[#d4bcf7]">
                    {match[1]}
                  </div>
                  <Highlight
                    theme={themes.dracula}
                    code={text}
                    language={normalizeLanguage(match[1])}
                  >
                    {({ className: hlClass, style, tokens, getLineProps, getTokenProps }) => (
                      <pre
                        className={`${hlClass} overflow-x-auto p-3 text-[12.5px] leading-5`}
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
            return (
              <code className="rounded-md border border-[var(--border-subtle)] bg-[var(--bg-surface-container)] px-1.5 py-0.5 font-[var(--font-mono)] text-[0.88em] font-semibold text-[var(--text-heading)]">
                {children}
              </code>
            );
          },
          pre: ({ children }: { children?: ReactNode }) => <>{children}</>,
        }}
      >
        {content}
      </ReactMarkdown>
    </div>
  );
}
