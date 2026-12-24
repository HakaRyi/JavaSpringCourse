package com.springcourse.lms.course.dto;


import com.springcourse.lms.course.model.Course;
import com.springcourse.lms.course.model.CourseLevel;
import com.springcourse.lms.lesson.dto.LessonSummaryResponse;

import java.time.Instant;
import java.util.List;

public record CourseDetailResponse(
        Long id,
        String slug,
        String title,
        String subtitle,
        String description,
        CourseLevel level,
        Integer durationHours,
        Integer lessonsCount,
        String instructorName,
        String thumbnailUrl,
        Integer moduleOrder,
        String prerequisites,
        String learningOutcomes,
        String techStack,
        int completedLessonsCount,
        int progressPercent,
        Instant createdAt,
        Instant updatedAt,
        List<LessonSummaryResponse> lessons
) {
    public static CourseDetailResponse from(Course course, List<LessonSummaryResponse> lessons) {
        int totalLessons = lessons.isEmpty()
                ? (course.getLessonsCount() == null ? 0 : course.getLessonsCount())
                : lessons.size();
        int completedCount = (int) lessons.stream().filter(LessonSummaryResponse::completed).count();
        int percent = totalLessons == 0 ? 0 : (int) Math.round((completedCount * 100.0) / totalLessons);
        return new CourseDetailResponse(
                course.getId(),
                course.getSlug(),
                course.getTitle(),
                course.getSubtitle(),
                course.getDescription(),
                course.getLevel(),
                course.getDurationHours(),
                course.getLessonsCount(),
                course.getInstructorName(),
                course.getThumbnailUrl(),
                course.getModuleOrder(),
                course.getPrerequisites(),
                course.getLearningOutcomes(),
                course.getTechStack(),
                completedCount,
                percent,
                course.getCreatedAt(),
                course.getUpdatedAt(),
                lessons
        );
    }
}
