package com.springcourse.lms.lesson.dto;

import java.util.Arrays;
import java.util.List;

public record LessonDetailResponse(
        Long id,
        String slug,
        String courseSlug,
        String courseTitle,
        Integer courseModuleOrder,
        Integer lessonOrder,
        String title,
        String summary,
        Integer estimatedMinutes,
        String teachingGoal,
        String problemStatement,
        String contentMarkdown,
        List<String> keyTakeaways,
        List<LessonCheckinResponse> checkins,
        LessonProgressResponse progress,
        String previousLessonSlug,
        String nextLessonSlug
) {
    public static List<String> splitTakeaways(String raw) {
        if (raw == null || raw.isBlank()) {
            return List.of();
        }
        return Arrays.stream(raw.split("\\|"))
                .map(String::trim)
                .filter(item -> !item.isEmpty())
                .toList();
    }
}
