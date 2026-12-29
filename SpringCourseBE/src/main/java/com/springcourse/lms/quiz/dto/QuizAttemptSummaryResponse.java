package com.springcourse.lms.quiz.dto;

import java.time.Instant;

public record QuizAttemptSummaryResponse(
        Long id,
        int totalQuestions,
        int correctCount,
        int scorePercent,
        boolean passed,
        int durationSeconds,
        Instant submittedAt
) {
}
