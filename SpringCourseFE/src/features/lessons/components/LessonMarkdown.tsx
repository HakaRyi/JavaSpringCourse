import { useState, type ReactNode } from 'react';
import ReactMarkdown from 'react-markdown';
import remarkGfm from 'remark-gfm';
import { Highlight, themes } from 'prism-react-renderer';
import { Check, Copy } from 'lucide-react';

interface CodeBlockProps {
  language: string;
  code: string;
}

function normalizeLanguage(lang: string): string {
  const lower = lang.toLowerCase();
  if (lower === 'yml') return 'yaml';
  if (lower === 'sh' || lower === 'shell' || lower === 'console') return 'bash';
  if (lower === 'xml' || lower === 'html') return 'markup';
  if (lower === 'http' || lower === 'text' || lower === 'txt') return 'markdown';
  return lower || 'java';
}

function CodeBlock({ language, code }: CodeBlockProps) {
  const [copied, setCopied] = useState(false);
  const displayLang = language || 'code';
  const prismLang = normalizeLanguage(displayLang);

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(code);
      setCopied(true);
      setTimeout(() => setCopied(false), 1800);
    } catch {
      setCopied(false);
    }
  };

  return (
    <div className="my-5 overflow-hidden rounded-2xl border-2 border-[var(--border-ink)] bg-[#150b26] shadow-[3px_3px_0px_var(--shadow-ink)]">
      <div className="flex items-center justify-between border-b border-[#513d6f] bg-[#241041] px-4 py-2">
        <div className="flex items-center gap-2">
          <span className="h-2.5 w-2.5 rounded-full bg-[#ff5f56]" aria-hidden="true" />
          <span className="h-2.5 w-2.5 rounded-full bg-[#ffbd2e]" aria-hidden="true" />
          <span className="h-2.5 w-2.5 rounded-full bg-[#27c93f]" aria-hidden="true" />
          <span className="ml-2 font-[var(--font-mono)] text-[11px] font-semibold uppercase tracking-wider text-[#d4bcf7]">
            {displayLang}
          </span>
        </div>

        <button
          type="button"
          onClick={handleCopy}
          className="inline-flex items-center gap-1.5 rounded-full border border-[#826da3] bg-[#392757] px-2.5 py-1 text-[11px] font-semibold text-[#f7edff] transition-colors hover:bg-spring-leaf hover:text-[#181d17] hover:border-spring-leaf cursor-pointer"
        >
          {copied ? (
            <>
              <Check className="h-3.5 w-3.5" />
              <span>Đã chép</span>
            </>
          ) : (
            <>
              <Copy className="h-3.5 w-3.5" />
              <span>Copy</span>
            </>
          )}
        </button>
      </div>

      <Highlight theme={themes.dracula} code={code} language={prismLang}>
        {({ className, style, tokens, getLineProps, getTokenProps }) => (
          <pre
            className={`${className} plum-scroll overflow-x-auto p-4 text-[13px] leading-6`}
            style={{ ...style, background: 'transparent', margin: 0 }}
          >
            {tokens.map((line, i) => (
              <div key={i} {...getLineProps({ line })}>
                <span className="mr-4 inline-block w-6 select-none text-right text-[11px] text-[#826da3]">
                  {i + 1}
                </span>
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

interface LessonMarkdownProps {
  content: string;
}

export function LessonMarkdown({ content }: LessonMarkdownProps) {
  return (
    <div className="lesson-prose text-[15px] leading-[1.8] text-[var(--text-primary)]">
      <ReactMarkdown
        remarkPlugins={[remarkGfm]}
        components={{
          h2: ({ children }: { children?: ReactNode }) => (
            <h2 className="mt-10 mb-4 flex items-center gap-2.5 border-b-2 border-[var(--border-subtle)] pb-2 font-[var(--font-display)] text-2xl leading-snug text-[var(--text-heading)] first:mt-0">
              <span className="h-5 w-1.5 shrink-0 rounded-full bg-spring-leaf" />
              <span>{children}</span>
            </h2>
          ),
          h3: ({ children }: { children?: ReactNode }) => (
            <h3 className="mt-7 mb-3 font-[var(--font-display)] text-xl leading-snug text-[var(--text-heading)]">
              {children}
            </h3>
          ),
          h4: ({ children }: { children?: ReactNode }) => (
            <h4 className="mt-5 mb-2 text-base font-bold text-[var(--text-heading)]">
              {children}
            </h4>
          ),
          p: ({ children }: { children?: ReactNode }) => (
            <p className="my-3.5 text-[15px] leading-[1.8] text-[var(--text-primary)]">
              {children}
            </p>
          ),
          ul: ({ children }: { children?: ReactNode }) => (
            <ul className="my-3.5 space-y-2 pl-6 list-disc marker:text-[var(--accent-primary)]">
              {children}
            </ul>
          ),
          ol: ({ children }: { children?: ReactNode }) => (
            <ol className="my-3.5 space-y-2 pl-6 list-decimal marker:font-bold marker:text-[var(--accent-primary)]">
              {children}
            </ol>
          ),
          li: ({ children }: { children?: ReactNode }) => (
            <li className="pl-1 leading-[1.75]">{children}</li>
          ),
          strong: ({ children }: { children?: ReactNode }) => (
            <strong className="font-bold text-[var(--text-heading)]">{children}</strong>
          ),
          blockquote: ({ children }: { children?: ReactNode }) => (
            <blockquote className="my-5 rounded-r-2xl border-l-4 border-spring-leaf bg-[var(--bg-surface-low)] px-5 py-3.5 text-sm italic text-[var(--text-primary)]">
              {children}
            </blockquote>
          ),
          hr: () => <hr className="my-8 border-t-2 border-dashed border-[var(--border-subtle)]" />,
          a: ({ href, children }: { href?: string; children?: ReactNode }) => (
            <a
              href={href}
              target="_blank"
              rel="noreferrer"
              className="font-semibold text-[var(--accent-primary)] underline underline-offset-2 hover:opacity-80"
            >
              {children}
            </a>
          ),
          table: ({ children }: { children?: ReactNode }) => (
            <div className="my-5 overflow-x-auto rounded-2xl border-2 border-[var(--border-ink)] bg-[var(--bg-surface)]">
              <table className="w-full border-collapse text-left text-sm">{children}</table>
            </div>
          ),
          thead: ({ children }: { children?: ReactNode }) => (
            <thead className="border-b-2 border-[var(--border-ink)] bg-[var(--bg-surface-container)] text-xs font-bold uppercase tracking-wider text-[var(--text-heading)]">
              {children}
            </thead>
          ),
          th: ({ children }: { children?: ReactNode }) => (
            <th className="px-4 py-3 whitespace-nowrap">{children}</th>
          ),
          td: ({ children }: { children?: ReactNode }) => (
            <td className="border-t border-[var(--border-subtle)] px-4 py-3 align-top">
              {children}
            </td>
          ),
          code: ({ className, children, ...props }) => {
            const match = /language-(\w+)/.exec(className || '');
            const text = String(children).replace(/\n$/, '');
            const isBlock = Boolean(match) || text.includes('\n');
            if (isBlock) {
              return <CodeBlock language={match?.[1] ?? ''} code={text} />;
            }
            return (
              <code
                className="rounded-md border border-[var(--border-subtle)] bg-[var(--bg-surface-container)] px-1.5 py-0.5 font-[var(--font-mono)] text-[13px] font-medium text-[var(--text-heading)]"
                {...props}
              >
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
