package com.springcourse.lms.chat.controller;

import com.springcourse.lms.auth.model.AuthenticatedUser;
import com.springcourse.lms.chat.dto.AppendNoteRequest;
import com.springcourse.lms.chat.dto.ChatMessageResponse;
import com.springcourse.lms.chat.dto.SendChatMessageRequest;
import com.springcourse.lms.chat.dto.SendChatMessageResponse;
import com.springcourse.lms.chat.service.AiChatService;
import com.springcourse.lms.common.response.ApiResponse;
import com.springcourse.lms.lesson.dto.LessonProgressResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/chat")
@Tag(name = "AI Study Chat", description = "Trợ lý AI giải đáp thắc mắc và hỗ trợ ghi chú bài học (Gemini)")
public class AiChatController {

    private final AiChatService aiChatService;

    public AiChatController(AiChatService aiChatService) {
        this.aiChatService = aiChatService;
    }

    @GetMapping("/messages")
    @Operation(
            summary = "Lấy lịch sử hội thoại AI theo bài học hoặc toàn khóa",
            security = @SecurityRequirement(name = "bearerAuth")
    )
    public ApiResponse<List<ChatMessageResponse>> getMessages(
            @RequestParam(required = false) String lessonSlug,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        return ApiResponse.ok(aiChatService.getHistory(user, lessonSlug));
    }

    @PostMapping("/messages")
    @Operation(
            summary = "Gửi câu hỏi hoặc yêu cầu tóm tắt/tạo note cho trợ lý AI",
            security = @SecurityRequirement(name = "bearerAuth")
    )
    public ApiResponse<SendChatMessageResponse> sendMessage(
            @Valid @RequestBody SendChatMessageRequest request,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        return ApiResponse.ok(aiChatService.sendMessage(user, request));
    }

    @DeleteMapping("/messages")
    @Operation(
            summary = "Xóa lịch sử hội thoại AI trong ngữ cảnh hiện tại",
            security = @SecurityRequirement(name = "bearerAuth")
    )
    public ApiResponse<Void> clearMessages(
            @RequestParam(required = false) String lessonSlug,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        aiChatService.clearHistory(user, lessonSlug);
        return ApiResponse.ok("Đã xóa lịch sử trò chuyện AI", null);
    }

    @PostMapping("/lessons/{lessonSlug}/append-note")
    @Operation(
            summary = "Lưu thêm nội dung AI trả lời vào ghi chú cá nhân của bài học",
            security = @SecurityRequirement(name = "bearerAuth")
    )
    public ApiResponse<LessonProgressResponse> appendNoteToLesson(
            @PathVariable String lessonSlug,
            @Valid @RequestBody AppendNoteRequest request,
            @AuthenticationPrincipal AuthenticatedUser user
    ) {
        return ApiResponse.ok(
                "Đã lưu nội dung vào ghi chú bài học",
                aiChatService.appendNoteToLesson(user, lessonSlug, request.noteContent())
        );
    }
}
