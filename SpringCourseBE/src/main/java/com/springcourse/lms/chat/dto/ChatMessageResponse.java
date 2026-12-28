package com.springcourse.lms.chat.dto;

import com.springcourse.lms.chat.model.AiChatMessage;
import com.springcourse.lms.chat.model.ChatMessageRole;

import java.time.Instant;

public record ChatMessageResponse(
        Long id,
        ChatMessageRole role,
        String content,
        String lessonSlug,
        Instant createdAt
) {
    public static ChatMessageResponse from(AiChatMessage entity) {
        return new ChatMessageResponse(
                entity.getId(),
                entity.getRole(),
                entity.getContent(),
                entity.getLessonSlug(),
                entity.getCreatedAt()
        );
    }
}
