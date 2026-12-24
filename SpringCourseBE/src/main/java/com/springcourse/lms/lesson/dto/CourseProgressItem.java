package com.springcourse.lms.lesson.dto;

public record CourseProgressItem(
        String courseSlug,
        String courseTitle,
        Integer moduleOrder,
        int totalLessons,
        int completedLessons,
        int progressPercent
) {
}
