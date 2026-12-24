package com.springcourse.lms.lesson.dto;

import jakarta.validation.constraints.Size;

public record UpdateLessonProgressRequest(
        @Size(max = 100, message = "learnerKey không được vượt quá 100 ký tự")
        String learnerKey,
        boolean completed,
        @Size(max = 5000, message = "Ghi chú cá nhân không được vượt quá 5000 ký tự")
        String personalNotes
) {
    public String resolvedLearnerKey() {
        return (learnerKey == null || learnerKey.isBlank()) ? "default-learner" : learnerKey.trim();
    }
}
