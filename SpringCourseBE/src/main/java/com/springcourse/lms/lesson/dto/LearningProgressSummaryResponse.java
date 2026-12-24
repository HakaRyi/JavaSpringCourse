package com.springcourse.lms.lesson.dto;

import java.util.List;

public record LearningProgressSummaryResponse(
        String learnerKey,
        int totalCourses,
        int totalLessons,
        int completedLessons,
        int overallProgressPercent,
        String nextRecommendedCourseSlug,
        String nextRecommendedLessonSlug,
        String nextRecommendedLessonTitle,
        List<CourseProgressItem> courses
) {
}
