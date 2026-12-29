package com.springcourse.lms.quiz.dto;

import java.util.List;

public record QuizQuestionResponse(
        Long id,
        Integer questionOrder,
        String promptMarkdown,
        List<QuizOptionResponse> options,
        String correctOptionKey,
        String explanationMarkdown
) {
}
