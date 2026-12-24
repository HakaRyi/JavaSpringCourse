package com.springcourse.lms.lesson.dto;


import com.springcourse.lms.lesson.model.LessonProgress;
import java.time.Instant;

public record LessonProgressResponse(
        String lessonSlug,
        String learnerKey,
        boolean completed,
        String personalNotes,
        Instant completedAt,
        Instant updatedAt
) {
    public static LessonProgressResponse empty(String lessonSlug, String learnerKey) {
        return new LessonProgressResponse(lessonSlug, learnerKey, false, null, null, null);
    }

    public static LessonProgressResponse from(LessonProgress progress) {
        return new LessonProgressResponse(
                progress.getLesson().getSlug(),
                progress.getLearnerKey(),
                progress.isCompleted(),
                progress.getPersonalNotes(),
                progress.getCompletedAt(),
                progress.getUpdatedAt()
        );
    }
}
