import { useEffect, useRef, useState, type KeyboardEvent } from 'react';
import { Link, useMatch } from 'react-router-dom';
import {
  AlertCircle,
  BookOpen,
  Compass,
  Loader2,
  Maximize2,
  MessageCircleQuestion,
  Minimize2,
  NotebookPen,
  Send,
  Sparkles,
  Trash2,
  X,
} from 'lucide-react';
import { useAuth } from '../../../lib/auth';
import { extractApiError } from '../../../lib/api';
import { useLessonDetail } from '../../lessons/hooks/useLessons';
import {
  useAppendAiNote,
  useChatHistory,
  useClearChatHistory,
  useSendChatMessage,
} from '../hooks/useAiChat';
import type { ChatMode } from '../types';
import { ChatMessageBubble } from './ChatMessageBubble';

interface QuickPrompt {
  label: string;
  message: string;
  mode: ChatMode;
}

const LESSON_QUICK_PROMPTS: QuickPrompt[] = [
  {
    label: '📝 Tóm tắt thành Note',
    message: 'Hãy tóm tắt bài học này thành ghi chú ngắn gọn, dễ nhớ để mình lưu lại.',
    mode: 'note',
  },
  {
    label: '💡 Giải thích dễ hiểu',
    message: 'Giải thích lại trọng tâm bài học này bằng ví dụ đời thường thật dễ hiểu giúp mình.',
    mode: 'qa',
  },
  {
    label: '🎯 Tạo 3 câu ôn tập',
    message: 'Tạo cho mình 3 câu hỏi active recall bám sát bài học này để tự kiểm tra kiến thức.',
    mode: 'quiz',
  },
  {
    label: '⚠️ Lỗi hay gặp',
    message: 'Khi áp dụng kiến thức bài này vào dự án thực tế thì người mới hay mắc lỗi gì?',
    mode: 'qa',
  },
];

const GLOBAL_QUICK_PROMPTS: QuickPrompt[] = [
  {
    label: '🗺️ Gợi ý lộ trình học',
    message: 'Gợi ý giúp mình cách học hiệu quả Java Core, Spring Boot 4 và AI Engineering trên web này.',
    mode: 'qa',
  },
  {
    label: '☕ Giải thích IoC / DI',
    message: 'Giải thích ngắn gọn IoC và Dependency Injection trong Spring Boot bằng ví dụ đời thường.',
    mode: 'qa',
  },
  {
    label: '🤖 RAG hoạt động ra sao?',
    message: 'Tóm tắt luồng hoạt động cơ bản của RAG thành ghi chú ngắn gọn giúp mình.',
    mode: 'note',
  },
];

export function AiStudyChatWidget() {
  const { isAuthenticated } = useAuth();
  const lessonMatch = useMatch('/lessons/:slug');
  const lessonSlug = lessonMatch?.params.slug;

  const { data: activeLesson } = useLessonDetail(lessonSlug);

  const [isOpen, setIsOpen] = useState(false);
  const [isExpanded, setIsExpanded] = useState(false);
  const [mode, setMode] = useState<ChatMode>('qa');
  const [draft, setDraft] = useState('');
  const [pendingUserText, setPendingUserText] = useState<string | null>(null);
  const [errorText, setErrorText] = useState<string | null>(null);
  const [confirmClear, setConfirmClear] = useState(false);
  const [savingMessageId, setSavingMessageId] = useState<number | null>(null);
  const [savedMessageIds, setSavedMessageIds] = useState<Set<number>>(new Set());

  const messagesEndRef = useRef<HTMLDivElement | null>(null);
  const textareaRef = useRef<HTMLTextAreaElement | null>(null);

  const {
    data: messages = [],
    isLoading: isLoadingHistory,
    isError: isHistoryError,
  } = useChatHistory(lessonSlug, isOpen);

  const sendMutation = useSendChatMessage(lessonSlug);
  const clearMutation = useClearChatHistory(lessonSlug);
  const appendNoteMutation = useAppendAiNote(lessonSlug);

  useEffect(() => {
    setErrorText(null);
    setConfirmClear(false);
    setPendingUserText(null);
    setSavingMessageId(null);
    setSavedMessageIds(new Set());
  }, [lessonSlug]);

  useEffect(() => {
    if (isOpen) {
      messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
    }
  }, [messages.length, pendingUserText, isOpen]);

  useEffect(() => {
    if (isOpen && isAuthenticated) {
      textareaRef.current?.focus();
    }
  }, [isOpen, isAuthenticated]);

  const handleClose = () => {
    setIsOpen(false);
    setConfirmClear(false);
  };

  const handleSend = (text: string, targetMode: ChatMode = mode) => {
    const trimmed = text.trim();
    if (!trimmed || sendMutation.isPending) return;

    setErrorText(null);
    setConfirmClear(false);
    setPendingUserText(trimmed);
    setDraft('');

    sendMutation.mutate(
      {
        message: trimmed,
        mode: targetMode,
      },
      {
        onSettled: () => {
          setPendingUserText(null);
        },
        onError: (err) => {
          setDraft(trimmed);
          setErrorText(
            extractApiError(
              err,
              'Không thể nhận phản hồi từ trợ lý AI. Vui lòng thử lại sau.',
            ),
          );
        },
      },
    );
  };

  const handleKeyDown = (event: KeyboardEvent<HTMLTextAreaElement>) => {
    if (event.key === 'Escape') {
      handleClose();
      return;
    }
    if (event.key === 'Enter' && !event.shiftKey) {
      event.preventDefault();
      handleSend(draft);
    }
  };

  const handleSaveToNote = (messageId: number, content: string) => {
    if (!lessonSlug || appendNoteMutation.isPending) return;
    setErrorText(null);
    setSavingMessageId(messageId);
    appendNoteMutation.mutate(content, {
      onSuccess: () => {
        setSavedMessageIds((prev) => {
          const next = new Set(prev);
          next.add(messageId);
          return next;
        });
      },
      onError: (err) => {
        setErrorText(
          extractApiError(
            err,
            'Không thể lưu nội dung vào ghi chú bài học. Vui lòng thử lại.',
          ),
        );
      },
      onSettled: () => {
        setSavingMessageId(null);
      },
    });
  };

  const handleConfirmClear = () => {
    setErrorText(null);
    clearMutation.mutate(undefined, {
      onSuccess: () => {
        setConfirmClear(false);
        setSavedMessageIds(new Set());
      },
      onError: (err) => {
        setErrorText(
          extractApiError(err, 'Không thể xóa lịch sử trò chuyện. Vui lòng thử lại.'),
        );
      },
    });
  };

  const quickPrompts = lessonSlug ? LESSON_QUICK_PROMPTS : GLOBAL_QUICK_PROMPTS;
  const contextLabel = lessonSlug
    ? activeLesson
      ? `Bài ${activeLesson.lessonOrder}: ${activeLesson.title}`
      : 'Đang đọc bài học'
    : 'Hỏi đáp toàn khóa';

  return (
    <div className="fixed right-4 bottom-4 z-50 flex flex-col items-end sm:right-6 sm:bottom-6">
      {isOpen && (
        <section
          role="dialog"
          aria-label="SpringLeaf AI Tutor Chat Box"
          className={`cartoon-border cartoon-shadow mb-3 flex flex-col overflow-hidden rounded-[24px] bg-[var(--bg-surface)] transition-all duration-200 ${
            isExpanded
              ? 'h-[min(88vh,820px)] w-[calc(100vw-2rem)] sm:w-[680px] lg:w-[760px]'
              : 'h-[min(80vh,680px)] w-[calc(100vw-2rem)] sm:w-[480px] md:w-[540px]'
          }`}
        >
          {/* Header */}
          <header className="flex items-start justify-between gap-2 border-b-2 border-[var(--border-ink)] bg-[var(--bg-band-plum)] px-4 py-3 text-[#f7edff]">
            <div className="min-w-0">
              <div className="flex items-center gap-2">
                <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full border border-spring-leaf bg-[#321b56] text-spring-leaf">
                  <Sparkles className="h-4 w-4" />
                </span>
                <h2 className="truncate font-[var(--font-display)] text-base text-white">
                  SpringLeaf AI Tutor
                </h2>
              </div>
              <p className="mt-1 flex items-center gap-1.5 truncate text-[11px] font-medium text-[#d4bcf7]">
                {lessonSlug ? (
                  <BookOpen className="h-3 w-3 shrink-0 text-spring-leaf" />
                ) : (
                  <Compass className="h-3 w-3 shrink-0 text-spring-leaf" />
                )}
                <span className="truncate">{contextLabel}</span>
              </p>
            </div>

            <div className="flex shrink-0 items-center gap-1">
              {isAuthenticated && messages.length > 0 && (
                <button
                  type="button"
                  onClick={() => setConfirmClear((prev) => !prev)}
                  title="Xóa lịch sử đoạn chat"
                  aria-label="Xóa lịch sử đoạn chat"
                  className="rounded-lg p-1.5 text-[#d4bcf7] transition-colors hover:bg-[#392757] hover:text-rose-300 cursor-pointer"
                >
                  <Trash2 className="h-4 w-4" />
                </button>
              )}
              <button
                type="button"
                onClick={() => setIsExpanded((prev) => !prev)}
                title={isExpanded ? 'Thu gọn khung chat' : 'Mở rộng khung chat'}
                aria-label={isExpanded ? 'Thu gọn khung chat' : 'Mở rộng khung chat'}
                className="hidden rounded-lg p-1.5 text-[#d4bcf7] transition-colors hover:bg-[#392757] hover:text-white sm:inline-flex cursor-pointer"
              >
                {isExpanded ? (
                  <Minimize2 className="h-4 w-4" />
                ) : (
                  <Maximize2 className="h-4 w-4" />
                )}
              </button>
              <button
                type="button"
                onClick={handleClose}
                title="Đóng chat box"
                aria-label="Đóng chat box"
                className="rounded-lg p-1.5 text-[#d4bcf7] transition-colors hover:bg-[#392757] hover:text-white cursor-pointer"
              >
                <X className="h-4 w-4" />
              </button>
            </div>
          </header>

          {/* Inline clear confirmation */}
          {confirmClear && (
            <div className="flex items-center justify-between gap-2 border-b border-[var(--border-subtle)] bg-[var(--accent-warning-bg)] px-4 py-2 text-xs text-[var(--accent-warning-text)]">
              <span className="font-semibold">Xóa lịch sử đoạn chat này?</span>
              <div className="flex items-center gap-1.5">
                <button
                  type="button"
                  onClick={() => setConfirmClear(false)}
                  className="rounded-full border border-[var(--border-ink)] bg-[var(--bg-surface)] px-2.5 py-0.5 font-semibold text-[var(--text-heading)] cursor-pointer"
                >
                  Hủy
                </button>
                <button
                  type="button"
                  onClick={handleConfirmClear}
                  disabled={clearMutation.isPending}
                  className="rounded-full border border-[var(--border-ink)] bg-rose-600 px-2.5 py-0.5 font-bold text-white disabled:opacity-60 cursor-pointer"
                >
                  {clearMutation.isPending ? 'Đang xóa...' : 'Xóa'}
                </button>
              </div>
            </div>
          )}

          {/* Body */}
          {!isAuthenticated ? (
            <div className="flex flex-1 flex-col items-center justify-center p-6 text-center">
              <div className="cartoon-border flex h-14 w-14 items-center justify-center rounded-2xl bg-[var(--accent-secondary-bg)] text-[var(--accent-secondary-text)]">
                <Sparkles className="h-7 w-7" />
              </div>
              <h3 className="mt-4 font-[var(--font-display)] text-lg text-[var(--text-heading)]">
                Đăng nhập để trò chuyện với AI
              </h3>
              <p className="mt-2 text-xs leading-relaxed text-[var(--text-muted)]">
                Trợ lý AI sẽ ghi nhớ lịch sử hỏi đáp theo từng bài học và hỗ trợ bạn
                lưu kiến thức thẳng vào sổ tay cá nhân.
              </p>
              <Link
                to="/login"
                onClick={handleClose}
                className="cartoon-btn cartoon-border cartoon-shadow-sm mt-5 inline-flex items-center justify-center rounded-full bg-[var(--accent-primary)] px-5 py-2.5 text-sm font-bold text-[var(--accent-on-primary)]"
              >
                Đăng nhập ngay
              </Link>
            </div>
          ) : (
            <>
              <div className="no-scrollbar flex-1 space-y-3.5 overflow-y-auto px-4 py-4">
                {isLoadingHistory ? (
                  <div className="flex h-full items-center justify-center gap-2 text-xs font-medium text-[var(--text-muted)]">
                    <Loader2 className="h-4 w-4 animate-spin text-[var(--accent-primary)]" />
                    <span>Đang tải lịch sử hội thoại...</span>
                  </div>
                ) : isHistoryError ? (
                  <div className="rounded-xl border-2 border-rose-400 bg-rose-50 p-3 text-xs text-rose-700">
                    Không thể tải lịch sử chat. Hãy kiểm tra Backend đã chạy chưa.
                  </div>
                ) : messages.length === 0 && !pendingUserText ? (
                  <div className="space-y-4">
                    <div className="rounded-2xl border-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)] p-4">
                      <p className="font-[var(--font-display)] text-sm text-[var(--text-heading)]">
                        {lessonSlug
                          ? 'Mình đã nắm ngữ cảnh bài học bạn đang xem!'
                          : 'Xin chào! Mình là trợ lý học tập SpringLeaf AI.'}
                      </p>
                      <p className="mt-1.5 text-xs leading-relaxed text-[var(--text-muted)]">
                        {lessonSlug
                          ? 'Bạn có thể hỏi bất kỳ phần nào khó hiểu, tạo câu ôn tập hoặc yêu cầu tóm tắt thành ghi chú rồi bấm "Lưu vào ghi chú" ngay bên dưới câu trả lời.'
                          : 'Hãy hỏi mình về Java Core, Spring Boot 4, AI Engineering hoặc chọn nhanh một gợi ý bên dưới.'}
                      </p>
                    </div>

                    <div className="flex flex-wrap gap-2">
                      {quickPrompts.map((prompt) => (
                        <button
                          key={prompt.label}
                          type="button"
                          onClick={() => handleSend(prompt.message, prompt.mode)}
                          className="cartoon-border rounded-full bg-[var(--bg-surface)] px-3 py-1.5 text-xs font-semibold text-[var(--text-heading)] transition-colors hover:bg-[var(--accent-secondary-bg)] cursor-pointer"
                        >
                          {prompt.label}
                        </button>
                      ))}
                    </div>
                  </div>
                ) : (
                  <>
                    {messages.map((message) => (
                      <ChatMessageBubble
                        key={message.id}
                        message={message}
                        canSaveToNote={Boolean(lessonSlug)}
                        isSavingNote={savingMessageId === message.id}
                        noteSaved={savedMessageIds.has(message.id)}
                        onSaveToNote={(content) => handleSaveToNote(message.id, content)}
                      />
                    ))}

                    {pendingUserText && (
                      <ChatMessageBubble
                        message={{
                          id: -1,
                          role: 'USER',
                          content: pendingUserText,
                          lessonSlug: lessonSlug ?? null,
                          createdAt: '',
                        }}
                        canSaveToNote={false}
                        isPendingPlaceholder
                      />
                    )}

                    {sendMutation.isPending && (
                      <div className="flex items-center gap-2">
                        <div className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full border-2 border-[var(--border-ink)] bg-[#241041] text-spring-leaf">
                          <Sparkles className="h-3.5 w-3.5 animate-pulse" />
                        </div>
                        <div className="inline-flex items-center gap-2 rounded-2xl rounded-tl-sm border-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)] px-3.5 py-2 text-xs font-medium text-[var(--text-muted)]">
                          <Loader2 className="h-3.5 w-3.5 animate-spin text-[var(--accent-primary)]" />
                          <span>AI đang suy nghĩ...</span>
                        </div>
                      </div>
                    )}
                  </>
                )}

                {errorText && (
                  <div
                    role="alert"
                    className="flex items-start gap-2 rounded-xl border-2 border-rose-500 bg-rose-50 p-3 text-xs font-medium text-rose-700"
                  >
                    <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" />
                    <span>{errorText}</span>
                  </div>
                )}

                <div ref={messagesEndRef} />
              </div>

              {/* Composer */}
              <div className="border-t-2 border-[var(--border-ink)] bg-[var(--bg-surface-low)] p-3">
                <div className="mb-2 flex items-center justify-between gap-2">
                  <div className="flex items-center gap-1.5">
                    <button
                      type="button"
                      onClick={() => setMode('qa')}
                      className={`inline-flex items-center gap-1 rounded-full border px-2.5 py-1 text-[11px] font-bold transition-colors cursor-pointer ${
                        mode === 'qa'
                          ? 'border-[var(--border-ink)] bg-[var(--accent-primary)] text-[var(--accent-on-primary)]'
                          : 'border-[var(--border-subtle)] bg-[var(--bg-surface)] text-[var(--text-muted)] hover:text-[var(--text-heading)]'
                      }`}
                    >
                      <MessageCircleQuestion className="h-3 w-3" />
                      <span>Hỏi đáp</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => setMode('note')}
                      className={`inline-flex items-center gap-1 rounded-full border px-2.5 py-1 text-[11px] font-bold transition-colors cursor-pointer ${
                        mode === 'note'
                          ? 'border-[var(--border-ink)] bg-[var(--accent-primary)] text-[var(--accent-on-primary)]'
                          : 'border-[var(--border-subtle)] bg-[var(--bg-surface)] text-[var(--text-muted)] hover:text-[var(--text-heading)]'
                      }`}
                    >
                      <NotebookPen className="h-3 w-3" />
                      <span>Tạo Note</span>
                    </button>
                  </div>

                  {lessonSlug && messages.length > 0 && (
                    <button
                      type="button"
                      onClick={() =>
                        handleSend(
                          'Tóm tắt bài học này thành ghi chú ngắn gọn để mình lưu lại.',
                          'note',
                        )
                      }
                      disabled={sendMutation.isPending}
                      className="text-[11px] font-semibold text-[var(--accent-primary)] hover:underline disabled:opacity-50 cursor-pointer"
                    >
                      + Tóm tắt bài này
                    </button>
                  )}
                </div>

                <div className="flex items-end gap-2">
                  <textarea
                    ref={textareaRef}
                    rows={1}
                    maxLength={2000}
                    value={draft}
                    onChange={(event) => setDraft(event.target.value)}
                    onKeyDown={handleKeyDown}
                    placeholder={
                      mode === 'note'
                        ? 'Nhập phần kiến thức muốn AI soạn thành note...'
                        : 'Đặt câu hỏi cho AI (Enter gửi, Shift+Enter xuống dòng)...'
                    }
                    className="cartoon-border no-scrollbar max-h-28 min-h-[40px] flex-1 resize-none rounded-2xl bg-[var(--bg-surface)] px-3.5 py-2.5 text-sm leading-snug text-[var(--text-primary)] placeholder:text-[var(--text-muted)]/70 focus:outline-none focus:ring-2 focus:ring-spring-leaf"
                  />

                  <button
                    type="button"
                    onClick={() => handleSend(draft)}
                    disabled={sendMutation.isPending || draft.trim().length === 0}
                    aria-label="Gửi tin nhắn"
                    className="cartoon-btn cartoon-border flex h-10 w-10 shrink-0 items-center justify-center rounded-2xl bg-[var(--accent-primary)] text-[var(--accent-on-primary)] shadow-[2px_2px_0px_var(--shadow-ink)] disabled:opacity-50 cursor-pointer"
                  >
                    {sendMutation.isPending ? (
                      <Loader2 className="h-4 w-4 animate-spin" />
                    ) : (
                      <Send className="h-4 w-4" />
                    )}
                  </button>
                </div>
              </div>
            </>
          )}
        </section>
      )}

      {/* Floating Launcher Button */}
      <button
        type="button"
        onClick={() => setIsOpen((prev) => !prev)}
        aria-expanded={isOpen}
        aria-label={isOpen ? 'Thu gọn trợ lý AI' : 'Mở trợ lý học tập AI'}
        className="cartoon-btn cartoon-border cartoon-shadow inline-flex items-center gap-2 rounded-full bg-[var(--bg-band-plum)] px-4 py-3 text-sm font-bold text-[#f7edff] cursor-pointer"
      >
        {isOpen ? (
          <>
            <X className="h-4 w-4 text-spring-leaf" />
            <span>Đóng AI</span>
          </>
        ) : (
          <>
            <Sparkles className="h-4 w-4 text-spring-leaf" />
            <span>Hỏi AI</span>
          </>
        )}
      </button>
    </div>
  );
}
