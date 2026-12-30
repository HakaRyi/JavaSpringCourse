package com.springcourse.lms.quiz.dto;

import com.springcourse.lms.course.model.CourseLevel;
import com.springcourse.lms.quiz.model.QuizType;

import java.time.Instant;

public record QuizSummaryResponse(
        Long id,
        String slug,
        QuizType quizType,
        String title,
        String description,
        Long courseId,
        String courseSlug,
        String courseTitle,
        Integer courseModuleOrder,
        CourseLevel courseLevel,
        Integer afterLessonOrder,
        Integer timeLimitMinutes,
        Integer passScorePercent,
        int questionCount,
        int attemptsCount,
        Integer bestScorePercent,
        boolean passed,
        Instant lastAttemptAt,
        int courseTotalLessons,
        int courseCompletedLessons,
        boolean courseCompleted,
        boolean unlocked
) {
}
