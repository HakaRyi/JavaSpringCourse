import { apiClient, type ApiResponse } from '../../lib/api';
import type { LessonProgress } from '../lessons/types';
import type { ChatMessage, SendChatPayload, SendChatResponse } from './types';

export async function fetchChatMessages(lessonSlug?: string): Promise<ChatMessage[]> {
  const { data } = await apiClient.get<ApiResponse<ChatMessage[]>>('/chat/messages', {
    params: lessonSlug ? { lessonSlug } : undefined,
  });
  return data.data;
}

export async function sendChatMessage(payload: SendChatPayload): Promise<SendChatResponse> {
  const { data } = await apiClient.post<ApiResponse<SendChatResponse>>(
    '/chat/messages',
    payload,
  );
  return data.data;
}

export async function clearChatMessages(lessonSlug?: string): Promise<void> {
  await apiClient.delete('/chat/messages', {
    params: lessonSlug ? { lessonSlug } : undefined,
  });
}

export async function appendAiNoteToLesson(
  lessonSlug: string,
  noteContent: string,
): Promise<LessonProgress> {
  const { data } = await apiClient.post<ApiResponse<LessonProgress>>(
    `/chat/lessons/${lessonSlug}/append-note`,
    { noteContent },
  );
  return data.data;
}
