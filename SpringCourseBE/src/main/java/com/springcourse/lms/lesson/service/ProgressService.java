package com.springcourse.lms.lesson.service;

import com.springcourse.lms.lesson.dto.LearningProgressSummaryResponse;
import com.springcourse.lms.lesson.dto.LessonProgressResponse;
import com.springcourse.lms.lesson.dto.UpdateLessonProgressRequest;

import java.util.List;
import java.util.Map;
import java.util.Set;

public interface ProgressService {

    LessonProgressResponse updateProgress(
            String lessonSlug,
            String learnerKey,
            UpdateLessonProgressRequest request
    );

    LearningProgressSummaryResponse getProgressSummary(String learnerKey);

    LessonProgressResponse getLessonProgress(Long lessonId, String lessonSlug, String learnerKey);

    Set<Long> getCompletedLessonIds(String learnerKey, List<Long> lessonIds);

    Map<Long, Integer> getCompletedCountsByCourse(String learnerKey);
}
