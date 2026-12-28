package com.springcourse.lms.chat.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record AppendNoteRequest(
        @NotBlank(message = "Nội dung ghi chú không được để trống")
        @Size(max = 4000, message = "Nội dung thêm vào ghi chú không được vượt quá 4.000 ký tự")
        String noteContent
) {
}
