package com.springcourse.lms.chat.dto;

public record SendChatMessageResponse(
        ChatMessageResponse userMessage,
        ChatMessageResponse assistantMessage
) {
}
