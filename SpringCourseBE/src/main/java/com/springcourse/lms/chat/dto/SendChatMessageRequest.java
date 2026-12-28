package com.springcourse.lms.chat.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record SendChatMessageRequest(
        @NotBlank(message = "Nội dung câu hỏi không được để trống")
        @Size(max = 2000, message = "Câu hỏi không được vượt quá 2.000 ký tự")
        String message,
        String lessonSlug,
        String mode
) {
}
