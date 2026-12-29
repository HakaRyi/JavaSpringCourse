package com.springcourse.lms.quiz.dto;

import com.springcourse.lms.quiz.model.QuizType;

import java.time.Instant;
import java.util.List;

public record QuizAttemptDetailResponse(
        Long id,
        String quizSlug,
        String quizTitle,
        QuizType quizType,
        String courseSlug,
        String courseTitle,
        Integer courseModuleOrder,
        Integer afterLessonOrder,
        int passScorePercent,
        int totalQuestions,
        int correctCount,
        int scorePercent,
        boolean passed,
        int durationSeconds,
        Instant submittedAt,
        List<QuizAttemptAnswerReviewResponse> reviews
) {
}
