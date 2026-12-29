package com.springcourse.lms.quiz.dto;

import java.util.List;

public record QuizAttemptAnswerReviewResponse(
        Long questionId,
        Integer questionOrder,
        String promptMarkdown,
        List<QuizOptionResponse> options,
        String selectedOptionKey,
        String correctOptionKey,
        boolean isCorrect,
        String explanationMarkdown
) {
}
