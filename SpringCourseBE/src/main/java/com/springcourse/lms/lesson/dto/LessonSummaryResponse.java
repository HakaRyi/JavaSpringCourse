package com.springcourse.lms.lesson.dto;


import com.springcourse.lms.lesson.model.Lesson;
public record LessonSummaryResponse(
        Long id,
        String slug,
        Integer lessonOrder,
        String title,
        String summary,
        Integer estimatedMinutes,
        String teachingGoal,
        String problemStatement,
        boolean completed
) {
    public static LessonSummaryResponse from(Lesson lesson, boolean completed) {
        return new LessonSummaryResponse(
                lesson.getId(),
                lesson.getSlug(),
                lesson.getLessonOrder(),
                lesson.getTitle(),
                lesson.getSummary(),
                lesson.getEstimatedMinutes(),
                lesson.getTeachingGoal(),
                lesson.getProblemStatement(),
                completed
        );
    }
}
