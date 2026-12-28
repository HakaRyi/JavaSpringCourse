package com.springcourse.lms.chat.client;

import com.springcourse.lms.chat.model.ChatMessageRole;

import java.util.List;

public interface AiModelClient {

    record ChatTurn(ChatMessageRole role, String content) {
    }

    String generateReply(String systemInstruction, List<ChatTurn> turns);
}
