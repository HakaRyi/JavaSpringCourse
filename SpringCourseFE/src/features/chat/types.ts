export type ChatRole = 'USER' | 'ASSISTANT';

export type ChatMode = 'qa' | 'note' | 'quiz';

export interface ChatMessage {
  id: number;
  role: ChatRole;
  content: string;
  lessonSlug: string | null;
  createdAt: string;
}

export interface SendChatPayload {
  message: string;
  lessonSlug?: string;
  mode?: ChatMode;
}

export interface SendChatResponse {
  userMessage: ChatMessage;
  assistantMessage: ChatMessage;
}
