package com.springcourse.lms.quiz.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

import java.util.List;

public record SubmitQuizAttemptRequest(
        @NotNull(message = "Danh sách câu trả lời không được để trống")
        @Valid
        List<QuizAnswerSubmission> answers,

        @Min(value = 0, message = "Thời gian làm bài không hợp lệ")
        Integer durationSeconds
) {
    public record QuizAnswerSubmission(
            @NotNull(message = "Thiếu questionId")
            Long questionId,
            String selectedOptionKey
    ) {
    }
}
