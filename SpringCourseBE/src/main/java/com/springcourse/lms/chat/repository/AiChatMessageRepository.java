package com.springcourse.lms.chat.repository;

import com.springcourse.lms.chat.model.AiChatMessage;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;

import java.util.List;

public interface AiChatMessageRepository extends JpaRepository<AiChatMessage, Long> {

    List<AiChatMessage> findTop50ByUserIdAndContextKeyOrderByCreatedAtAscIdAsc(Long userId, String contextKey);

    List<AiChatMessage> findTop16ByUserIdAndContextKeyOrderByCreatedAtDescIdDesc(Long userId, String contextKey);

    @Modifying
    void deleteByUserIdAndContextKey(Long userId, String contextKey);
}
