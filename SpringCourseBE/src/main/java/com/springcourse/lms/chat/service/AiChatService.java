package com.springcourse.lms.chat.service;

import com.springcourse.lms.auth.model.AuthenticatedUser;
import com.springcourse.lms.chat.dto.ChatMessageResponse;
import com.springcourse.lms.chat.dto.SendChatMessageRequest;
import com.springcourse.lms.chat.dto.SendChatMessageResponse;
import com.springcourse.lms.lesson.dto.LessonProgressResponse;

import java.util.List;

public interface AiChatService {

    List<ChatMessageResponse> getHistory(AuthenticatedUser user, String lessonSlug);

    SendChatMessageResponse sendMessage(AuthenticatedUser user, SendChatMessageRequest request);

    void clearHistory(AuthenticatedUser user, String lessonSlug);

    LessonProgressResponse appendNoteToLesson(AuthenticatedUser user, String lessonSlug, String noteContent);
}
