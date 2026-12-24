package com.springcourse.lms.course.dto;


import com.springcourse.lms.course.model.Course;
import com.springcourse.lms.course.model.CourseLevel;
import java.time.Instant;

public record CourseResponse(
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
        Instant updatedAt
) {
    public static CourseResponse from(Course course, int completedLessonsCount) {
        int totalLessons = course.getLessonsCount() == null ? 0 : course.getLessonsCount();
        int percent = totalLessons == 0 ? 0 : (int) Math.round((completedLessonsCount * 100.0) / totalLessons);
        return new CourseResponse(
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
                completedLessonsCount,
                percent,
                course.getCreatedAt(),
                course.getUpdatedAt()
        );
    }
}
