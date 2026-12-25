package com.springcourse.lms.lesson.service;

import com.springcourse.lms.lesson.dto.LearningProgressSummaryResponse;
import com.springcourse.lms.lesson.dto.LessonDetailResponse;
import com.springcourse.lms.lesson.dto.LessonProgressResponse;
import com.springcourse.lms.lesson.dto.LessonSummaryResponse;
import com.springcourse.lms.lesson.dto.UpdateLessonProgressRequest;

import java.util.List;

public interface LessonService {

    List<LessonSummaryResponse> getLessonsForCourse(String courseSlug, String learnerKey);

    List<LessonSummaryResponse> getLessonsForCourseEntity(Long courseId, String learnerKey);

    LessonDetailResponse getLessonDetail(String lessonSlug, String learnerKey);

    LessonProgressResponse updateProgress(
            String lessonSlug,
            String learnerKey,
            UpdateLessonProgressRequest request
    );

    LearningProgressSummaryResponse getProgressSummary(String learnerKey);
}
