import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '../../../lib/auth';
import {
  appendAiNoteToLesson,
  clearChatMessages,
  fetchChatMessages,
  sendChatMessage,
} from '../api';
import type { ChatMessage, SendChatPayload } from '../types';

function getChatQueryKey(userId: number | string | undefined, lessonSlug?: string) {
  return ['ai-chat', userId ?? 'guest', lessonSlug ?? 'global'] as const;
}

export function useChatHistory(lessonSlug?: string, enabled = true) {
  const { user, isAuthenticated } = useAuth();
  return useQuery({
    queryKey: getChatQueryKey(user?.id, lessonSlug),
    queryFn: () => fetchChatMessages(lessonSlug),
    enabled: enabled && isAuthenticated,
    staleTime: 30_000,
  });
}

export function useSendChatMessage(lessonSlug?: string) {
  const { user } = useAuth();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (payload: SendChatPayload) =>
      sendChatMessage({
        ...payload,
        lessonSlug,
      }),
    onSuccess: (response) => {
      const key = getChatQueryKey(user?.id, lessonSlug);
      queryClient.setQueryData<ChatMessage[]>(key, (previous = []) => [
        ...previous,
        response.userMessage,
        response.assistantMessage,
      ]);
    },
  });
}

export function useClearChatHistory(lessonSlug?: string) {
  const { user } = useAuth();
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: () => clearChatMessages(lessonSlug),
    onSuccess: () => {
      const key = getChatQueryKey(user?.id, lessonSlug);
      queryClient.setQueryData<ChatMessage[]>(key, []);
    },
  });
}

export function useAppendAiNote(lessonSlug?: string) {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (noteContent: string) => {
      if (!lessonSlug) {
        return Promise.reject(new Error('Chỉ có thể lưu ghi chú khi đang mở một bài học.'));
      }
      return appendAiNoteToLesson(lessonSlug, noteContent);
    },
    onSuccess: () => {
      if (lessonSlug) {
        queryClient.invalidateQueries({ queryKey: ['lesson', lessonSlug] });
      }
    },
  });
}
