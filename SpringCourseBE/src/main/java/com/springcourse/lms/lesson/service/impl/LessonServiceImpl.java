package com.springcourse.lms.lesson.service.impl;

import com.springcourse.lms.common.exception.ResourceNotFoundException;
import com.springcourse.lms.course.model.Course;
import com.springcourse.lms.course.repository.CourseRepository;
import com.springcourse.lms.lesson.dto.LessonCheckinResponse;
import com.springcourse.lms.lesson.dto.LessonDetailResponse;
import com.springcourse.lms.lesson.dto.LessonProgressResponse;
import com.springcourse.lms.lesson.dto.LessonSummaryResponse;
import com.springcourse.lms.lesson.model.Lesson;
import com.springcourse.lms.lesson.repository.LessonCheckinRepository;
import com.springcourse.lms.lesson.repository.LessonRepository;
import com.springcourse.lms.lesson.service.LessonService;
import com.springcourse.lms.lesson.service.ProgressService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Set;

@Service
@Transactional(readOnly = true)
public class LessonServiceImpl implements LessonService {

    private record AdjacentSlugs(String previous, String next) {
    }

    private final CourseRepository courseRepository;
    private final LessonRepository lessonRepository;
    private final LessonCheckinRepository checkinRepository;
    private final ProgressService progressService;

    public LessonServiceImpl(
            CourseRepository courseRepository,
            LessonRepository lessonRepository,
            LessonCheckinRepository checkinRepository,
            ProgressService progressService
    ) {
        this.courseRepository = courseRepository;
        this.lessonRepository = lessonRepository;
        this.checkinRepository = checkinRepository;
        this.progressService = progressService;
    }

    @Override
    public List<LessonSummaryResponse> getLessonsForCourse(String courseSlug, String learnerKey) {
        Course course = courseRepository.findBySlugAndPublishedTrue(courseSlug)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy khóa học: " + courseSlug));
        return getLessonsForCourseEntity(course.getId(), learnerKey);
    }

    @Override
    public List<LessonSummaryResponse> getLessonsForCourseEntity(Long courseId, String learnerKey) {
        List<Lesson> lessons = lessonRepository.findByCourseIdAndPublishedTrueOrderByLessonOrderAsc(courseId);
        if (lessons.isEmpty()) {
            return List.of();
        }
        List<Long> lessonIds = lessons.stream().map(Lesson::getId).toList();
        Set<Long> completedIds = progressService.getCompletedLessonIds(learnerKey, lessonIds);
        return lessons.stream()
                .map(lesson -> LessonSummaryResponse.from(lesson, completedIds.contains(lesson.getId())))
                .toList();
    }

    @Override
    public LessonDetailResponse getLessonDetail(String lessonSlug, String learnerKey) {
        Lesson lesson = lessonRepository.findBySlugWithCourse(lessonSlug)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học: " + lessonSlug));

        AdjacentSlugs adjacent = findAdjacentSlugs(lesson.getCourse().getId(), lesson.getId());
        List<LessonCheckinResponse> checkins = checkinRepository
                .findByLessonIdOrderByQuestionOrderAsc(lesson.getId()).stream()
                .map(LessonCheckinResponse::from)
                .toList();
        LessonProgressResponse progress = progressService.getLessonProgress(
                lesson.getId(),
                lesson.getSlug(),
                learnerKey
        );

        return toDetailResponse(lesson, checkins, progress, adjacent);
    }

    private AdjacentSlugs findAdjacentSlugs(Long courseId, Long currentLessonId) {
        List<Lesson> siblings = lessonRepository.findByCourseIdAndPublishedTrueOrderByLessonOrderAsc(courseId);
        for (int i = 0; i < siblings.size(); i++) {
            if (siblings.get(i).getId().equals(currentLessonId)) {
                String previousSlug = i > 0 ? siblings.get(i - 1).getSlug() : null;
                String nextSlug = i + 1 < siblings.size() ? siblings.get(i + 1).getSlug() : null;
                return new AdjacentSlugs(previousSlug, nextSlug);
            }
        }
        return new AdjacentSlugs(null, null);
    }

    private LessonDetailResponse toDetailResponse(
            Lesson lesson,
            List<LessonCheckinResponse> checkins,
            LessonProgressResponse progress,
            AdjacentSlugs adjacent
    ) {
        Course course = lesson.getCourse();
        return new LessonDetailResponse(
                lesson.getId(),
                lesson.getSlug(),
                course.getSlug(),
                course.getTitle(),
                course.getModuleOrder(),
                lesson.getLessonOrder(),
                lesson.getTitle(),
                lesson.getSummary(),
                lesson.getEstimatedMinutes(),
                lesson.getTeachingGoal(),
                lesson.getProblemStatement(),
                lesson.getContentMarkdown(),
                LessonDetailResponse.splitTakeaways(lesson.getKeyTakeaways()),
                checkins,
                progress,
                adjacent.previous(),
                adjacent.next()
        );
    }
}
